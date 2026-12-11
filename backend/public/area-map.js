// A small map picker for staff area centres. Coordinates stay in the form data,
// while staff select the point visually instead of typing numbers.
window.createAreaMapPicker = function createAreaMapPicker({
  latitude,
  longitude,
  onSelect,
}) {
  const valid = (lat, lng) =>
    Number.isFinite(lat) &&
    Number.isFinite(lng) &&
    lat >= 20 &&
    lat <= 27 &&
    lng >= 87.5 &&
    lng <= 93;
  const root = document.createElement("div");
  root.className = "area-map-picker";
  const viewport = document.createElement("div");
  viewport.className = "area-map-viewport";
  viewport.tabIndex = 0;
  viewport.setAttribute(
    "aria-label",
    "Area map. Tap or drag to choose a centre. Use arrow keys to move and Enter to select.",
  );
  const tiles = document.createElement("div");
  tiles.className = "area-map-tiles";
  const marker = document.createElement("div");
  marker.className = "area-map-marker";
  marker.setAttribute("aria-hidden", "true");
  viewport.append(tiles, marker);
  const controls = document.createElement("div");
  controls.className = "area-map-controls";
  const zoomIn = document.createElement("button");
  zoomIn.type = "button";
  zoomIn.textContent = "+";
  zoomIn.setAttribute("aria-label", "Zoom in");
  const zoomOut = document.createElement("button");
  zoomOut.type = "button";
  zoomOut.textContent = "−";
  zoomOut.setAttribute("aria-label", "Zoom out");
  controls.append(zoomIn, zoomOut);
  const attribution = document.createElement("a");
  attribution.href = "https://www.openstreetmap.org/copyright";
  attribution.target = "_blank";
  attribution.rel = "noopener noreferrer";
  attribution.className = "area-map-attribution";
  attribution.textContent = "© OpenStreetMap contributors";
  root.append(viewport, controls, attribution);

  let zoom = 13;
  let center = valid(Number(latitude), Number(longitude))
    ? { latitude: Number(latitude), longitude: Number(longitude) }
    : { latitude: 23.8103, longitude: 90.4125 };
  root.dataset.selected = String(valid(Number(latitude), Number(longitude)));
  const project = (point) => {
    const scale = 256 * 2 ** zoom;
    const sine = Math.sin((point.latitude * Math.PI) / 180);
    return {
      x: ((point.longitude + 180) / 360) * scale,
      y: (0.5 - Math.log((1 + sine) / (1 - sine)) / (4 * Math.PI)) * scale,
    };
  };
  const unproject = (point) => {
    const scale = 256 * 2 ** zoom;
    return {
      latitude:
        (Math.atan(Math.sinh(Math.PI * (1 - (2 * point.y) / scale))) * 180) /
        Math.PI,
      longitude: (point.x / scale) * 360 - 180,
    };
  };
  const draw = () => {
    const width = viewport.clientWidth || 420;
    const height = viewport.clientHeight || 240;
    const origin = project(center);
    const firstX = Math.floor((origin.x - width / 2) / 256);
    const lastX = Math.floor((origin.x + width / 2) / 256);
    const firstY = Math.floor((origin.y - height / 2) / 256);
    const lastY = Math.floor((origin.y + height / 2) / 256);
    const fragment = document.createDocumentFragment();
    for (let x = firstX; x <= lastX; x++) {
      for (let y = firstY; y <= lastY; y++) {
        if (x < 0 || y < 0 || x >= 2 ** zoom || y >= 2 ** zoom) continue;
        const tile = document.createElement("img");
        tile.alt = "";
        tile.draggable = false;
        tile.referrerPolicy = "strict-origin-when-cross-origin";
        tile.src = `https://tile.openstreetmap.org/${zoom}/${x}/${y}.png`;
        tile.style.left = `${x * 256 - origin.x + width / 2}px`;
        tile.style.top = `${y * 256 - origin.y + height / 2}px`;
        fragment.append(tile);
      }
    }
    tiles.replaceChildren(fragment);
    tiles.style.transform = "";
  };
  const select = () => {
    if (!valid(center.latitude, center.longitude)) return;
    root.dataset.selected = "true";
    onSelect(center);
  };
  let gesture;
  viewport.addEventListener("pointerdown", (event) => {
    gesture = {
      x: event.clientX,
      y: event.clientY,
      center: project(center),
    };
    viewport.setPointerCapture(event.pointerId);
  });
  viewport.addEventListener("pointermove", (event) => {
    if (!gesture) return;
    tiles.style.transform = `translate(${event.clientX - gesture.x}px, ${event.clientY - gesture.y}px)`;
  });
  viewport.addEventListener("pointerup", (event) => {
    if (!gesture) return;
    const dx = event.clientX - gesture.x;
    const dy = event.clientY - gesture.y;
    if (Math.hypot(dx, dy) > 5) {
      center = unproject({
        x: gesture.center.x - dx,
        y: gesture.center.y - dy,
      });
    } else {
      const rect = viewport.getBoundingClientRect();
      center = unproject({
        x: gesture.center.x + event.clientX - rect.left - rect.width / 2,
        y: gesture.center.y + event.clientY - rect.top - rect.height / 2,
      });
    }
    center.latitude = Math.max(20, Math.min(27, center.latitude));
    center.longitude = Math.max(87.5, Math.min(93, center.longitude));
    gesture = null;
    draw();
    select();
  });
  viewport.addEventListener("keydown", (event) => {
    const movements = {
      ArrowLeft: [-36, 0],
      ArrowRight: [36, 0],
      ArrowUp: [0, -36],
      ArrowDown: [0, 36],
    };
    if (event.key === "Enter") {
      select();
      return;
    }
    if (!movements[event.key]) return;
    event.preventDefault();
    const [dx, dy] = movements[event.key];
    const point = project(center);
    center = unproject({ x: point.x + dx, y: point.y + dy });
    center.latitude = Math.max(20, Math.min(27, center.latitude));
    center.longitude = Math.max(87.5, Math.min(93, center.longitude));
    draw();
    select();
  });
  viewport.addEventListener("pointercancel", () => {
    gesture = null;
    tiles.style.transform = "";
  });
  zoomIn.addEventListener("click", () => {
    zoom = Math.min(18, zoom + 1);
    draw();
  });
  zoomOut.addEventListener("click", () => {
    zoom = Math.max(6, zoom - 1);
    draw();
  });
  requestAnimationFrame(draw);
  return root;
};
