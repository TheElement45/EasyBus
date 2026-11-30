(function () {
    'use strict';

    var container = document.getElementById('tracking-map-container');
    var mapEl = document.getElementById('tracking-leaflet-map');
    var schematicEl = document.getElementById('tracking-schematic-panel');
    var controlsEl = document.getElementById('tracking-view-controls');

    if (!container || !mapEl || !schematicEl) {
        return;
    }

    function setVisible(el, visible) {
        el.hidden = !visible;
        el.classList.toggle('hidden', !visible);
    }

    function parseWaypoints(raw) {
        if (!raw) {
            return [];
        }
        return raw.split(';').map(function (pair) {
            var parts = pair.split(',');
            if (parts.length !== 2) {
                return null;
            }
            var lat = parseFloat(parts[0]);
            var lng = parseFloat(parts[1]);
            if (!Number.isFinite(lat) || !Number.isFinite(lng)) {
                return null;
            }
            return [lat, lng];
        }).filter(Boolean);
    }

    function parseOtherEnroute(raw) {
        if (!raw) {
            return [];
        }
        return raw.split(';').map(function (item) {
            var parts = item.split('|');
            if (parts.length !== 9) {
                return null;
            }
            var lat = parseFloat(parts[7]);
            var lng = parseFloat(parts[8]);
            if (!Number.isFinite(lat) || !Number.isFinite(lng) || !parts[0]) {
                return null;
            }
            var fill = /^#[0-9a-fA-F]{6}$/.test(parts[6]) ? parts[6] : '#10b981';
            return {
                tripId: parts[0],
                busNumber: parts[1],
                depCity: parts[2],
                arrCity: parts[3],
                liveStatus: parts[4],
                progressPct: parts[5],
                markerFill: fill,
                lat: lat,
                lng: lng
            };
        }).filter(Boolean);
    }

    function createOtherBusMarkerElement(color) {
        var wrap = document.createElement('div');
        wrap.className = 'tracking-other-bus-pin';
        wrap.style.setProperty('--pin-color', color);

        var pulse = document.createElement('span');
        pulse.className = 'tracking-other-bus-pulse';
        wrap.appendChild(pulse);

        var icon = document.createElement('i');
        icon.className = 'fa-solid fa-bus';
        icon.setAttribute('aria-hidden', 'true');
        wrap.appendChild(icon);
        return wrap;
    }

    var otherEnroute = parseOtherEnroute(container.dataset.otherEnroute || '');

    var waypoints = parseWaypoints(container.dataset.waypoints || '');
    var hasGeo = container.dataset.hasGeo === 'true';

    if (!hasGeo || typeof window.L === 'undefined' || waypoints.length < 2) {
        setVisible(mapEl, false);
        setVisible(schematicEl, true);
        if (controlsEl) {
            setVisible(controlsEl, false);
        }
        return;
    }

    var L = window.L;
    var progressPct = Math.max(0, Math.min(100, parseInt(container.dataset.progressPct || '0', 10) || 0));
    var midIndex = parseInt(container.dataset.midIndex || '-1', 10);
    var isCompleted = container.dataset.completed === 'true';
    var showPulse = container.dataset.showPulse === 'true';
    var markerFill = /^#[0-9a-fA-F]{6}$/.test(container.dataset.markerFill || '') ? container.dataset.markerFill : '#10b981';
    var travelledStroke = /^#[0-9a-fA-F]{6}$/.test(container.dataset.travelledStroke || '') ? container.dataset.travelledStroke : '#10b981';
    var remainingStroke = /^#[0-9a-fA-F]{6}$/.test(container.dataset.remainingStroke || '') ? container.dataset.remainingStroke : '#60a5fa';

    function interpolateAlongRoute(pts, pct) {
        if (pct <= 0) {
            return {
                busPos: pts[0],
                travelled: [],
                remaining: pts.slice()
            };
        }
        if (pct >= 100) {
            return {
                busPos: pts[pts.length - 1],
                travelled: pts.slice(),
                remaining: []
            };
        }

        var segLen = [];
        var totalLen = 0;
        for (var i = 0; i < pts.length - 1; i++) {
            var d = Math.hypot(pts[i + 1][0] - pts[i][0], pts[i + 1][1] - pts[i][1]);
            segLen.push(d);
            totalLen += d;
        }

        var target = totalLen * (pct / 100.0);
        var acc = 0;
        var segIdx = pts.length - 2;
        var t = 1;
        for (var j = 0; j < segLen.length; j++) {
            if (acc + segLen[j] >= target) {
                segIdx = j;
                t = segLen[j] > 0 ? (target - acc) / segLen[j] : 0;
                break;
            }
            acc += segLen[j];
        }

        var busLat = pts[segIdx][0] + t * (pts[segIdx + 1][0] - pts[segIdx][0]);
        var busLng = pts[segIdx][1] + t * (pts[segIdx + 1][1] - pts[segIdx][1]);
        var busPos = [busLat, busLng];

        var travelled = pts.slice(0, segIdx + 1);
        travelled.push(busPos);

        var remaining = [busPos].concat(pts.slice(segIdx + 1));
        return {
            busPos: busPos,
            travelled: travelled,
            remaining: remaining
        };
    }

    function createBusMarkerElement() {
        var wrap = document.createElement('div');
        wrap.className = 'tracking-bus-pin';
        wrap.style.setProperty('--pin-color', markerFill);

        if (showPulse) {
            var pulse = document.createElement('span');
            pulse.className = 'tracking-bus-pin-pulse';
            wrap.appendChild(pulse);
        }

        var icon = document.createElement('i');
        icon.className = 'fa-solid fa-bus';
        icon.setAttribute('aria-hidden', 'true');
        wrap.appendChild(icon);
        return wrap;
    }

    function buildPopupNode() {
        var root = document.createElement('div');
        root.className = 'tracking-popup-body';

        var title = document.createElement('strong');
        title.className = 'tracking-popup-title';
        title.textContent = 'Bus ' + (container.dataset.busNumber || '') + ' · ' + (container.dataset.liveStatus || '');
        root.appendChild(title);

        var rows = [
            ['Route', (container.dataset.depCity || '') + ' → ' + (container.dataset.arrCity || '')],
            ['Driver', container.dataset.driverName || '-'],
            ['Speed', (container.dataset.speed || '0') + ' km/h'],
            ['Progress', container.dataset.progressLabel || (progressPct + '%')]
        ];

        rows.forEach(function (pair) {
            var line = document.createElement('div');
            line.className = 'tracking-popup-row';
            var label = document.createElement('span');
            label.textContent = pair[0] + ': ';
            var val = document.createElement('strong');
            val.textContent = pair[1];
            line.appendChild(label);
            line.appendChild(val);
            root.appendChild(line);
        });

        return root;
    }

    setVisible(mapEl, true);
    setVisible(schematicEl, false);
    if (controlsEl) {
        setVisible(controlsEl, true);
    }

    var map = L.map(mapEl, {
        zoomControl: false,
        attributionControl: true
    });
    L.control.zoom({ position: 'bottomright' }).addTo(map);

    var darkTiles = L.tileLayer('https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png?key=cb1_5hz2_1_5e6da1351de7b2e9ad4a7d06', {
        subdomains: 'abcd',
        maxZoom: 19,
        attribution: '&copy; OpenStreetMap contributors &copy; CARTO'
    });

    var switchedToFallback = false;
    darkTiles.on('tileerror', function () {
        if (switchedToFallback) {
            return;
        }
        switchedToFallback = true;
        map.removeLayer(darkTiles);
        L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
            maxZoom: 19,
            attribution: '&copy; OpenStreetMap contributors'
        }).addTo(map);
    });
    darkTiles.addTo(map);

    var routeState = interpolateAlongRoute(waypoints, progressPct);

    // Dark casing underneath route strokes for crisp separation over map labels
    L.polyline(waypoints, {
        color: '#0f172a',
        weight: 9,
        opacity: 0.85,
        lineCap: 'round',
        lineJoin: 'round'
    }).addTo(map);

    if (routeState.travelled.length >= 2) {
        L.polyline(routeState.travelled, {
            color: travelledStroke,
            weight: 5,
            opacity: 0.95,
            lineCap: 'round',
            lineJoin: 'round'
        }).addTo(map);
    }

    if (routeState.remaining.length >= 2) {
        L.polyline(routeState.remaining, {
            color: remainingStroke,
            weight: 4,
            dashArray: '8 10',
            opacity: 0.9,
            lineCap: 'round',
            lineJoin: 'round'
        }).addTo(map);
    }

    var originPt = waypoints[0];
    var destPt = waypoints[waypoints.length - 1];

    L.circleMarker(originPt, {
        radius: 7,
        color: '#0f172a',
        weight: 2,
        fillColor: '#f8fafc',
        fillOpacity: 1
    }).bindTooltip((container.dataset.depCity || '') + ' · ' + (container.dataset.depTime || ''), {
        permanent: true,
        direction: 'top',
        offset: [0, -8],
        className: 'tracking-map-tooltip'
    }).addTo(map);

    if (midIndex > 0 && midIndex < waypoints.length - 1 && container.dataset.midCheckpoint) {
        L.circleMarker(waypoints[midIndex], {
            radius: 5,
            color: '#0f172a',
            weight: 2,
            fillColor: '#94a3b8',
            fillOpacity: 1
        }).bindTooltip(container.dataset.midCheckpoint, {
            direction: 'top',
            offset: [0, -6],
            className: 'tracking-map-tooltip'
        }).addTo(map);
    }

    L.circleMarker(destPt, {
        radius: 7,
        color: '#0f172a',
        weight: 2,
        fillColor: isCompleted ? '#6ee7b7' : '#f8fafc',
        fillOpacity: 1
    }).bindTooltip((container.dataset.arrCity || '') + ' · ' + (container.dataset.arrTime || ''), {
        permanent: true,
        direction: 'bottom',
        offset: [0, 8],
        className: 'tracking-map-tooltip'
    }).addTo(map);

    var busIcon = L.divIcon({
        className: 'tracking-bus-marker-wrap',
        html: createBusMarkerElement(),
        iconSize: [34, 34],
        iconAnchor: [17, 17]
    });

    L.marker(routeState.busPos, {
        icon: busIcon,
        zIndexOffset: 500
    }).bindPopup(buildPopupNode()).addTo(map);

    otherEnroute.forEach(function (item) {
        var otherIcon = L.divIcon({
            className: 'tracking-other-bus-wrap',
            html: createOtherBusMarkerElement(item.markerFill),
            iconSize: [24, 24],
            iconAnchor: [12, 12]
        });
        var tooltipText = 'Bus ' + item.busNumber + ' · ' + item.depCity + ' → ' + item.arrCity
            + ' · ' + item.liveStatus + ' (' + item.progressPct + '%) — Click to track';

        L.marker([item.lat, item.lng], {
            icon: otherIcon,
            zIndexOffset: 250
        }).bindTooltip(tooltipText, {
            direction: 'top',
            offset: [0, -14],
            className: 'tracking-map-tooltip'
        }).on('click', function () {
            window.location.href = 'ScheduleServlet?view=tracking&tripId=' + encodeURIComponent(item.tripId);
        }).addTo(map);
    });

    var routeBounds = L.latLngBounds(waypoints);
    function fitRoute() {
        map.fitBounds(routeBounds, {
            paddingTopLeft: [48, 72],
            paddingBottomRight: [48, 136],
            maxZoom: 12
        });
    }

    fitRoute();

    var viewButtons = document.querySelectorAll('[data-map-view]');
    var recenterBtn = document.querySelector('[data-map-recenter]');

    function setActiveView(mode) {
        var showMap = mode === 'map';
        setVisible(mapEl, showMap);
        setVisible(schematicEl, !showMap);
        if (recenterBtn) {
            setVisible(recenterBtn, showMap);
        }
        viewButtons.forEach(function (btn) {
            var active = btn.dataset.mapView === mode;
            btn.classList.toggle('is-active', active);
            btn.setAttribute('aria-pressed', active ? 'true' : 'false');
        });
        if (showMap) {
            map.invalidateSize();
            fitRoute();
        }
    }

    viewButtons.forEach(function (btn) {
        btn.addEventListener('click', function () {
            setActiveView(btn.dataset.mapView || 'map');
        });
    });

    if (recenterBtn) {
        recenterBtn.addEventListener('click', function () {
            fitRoute();
        });
    }

    window.addEventListener('resize', function () {
        if (!mapEl.hidden) {
            map.invalidateSize();
        }
    });
})();
