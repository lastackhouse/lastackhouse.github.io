// Draws the fieldwork map on the research page.
// The sites and colours come from data/fieldsites.yml, so edit that file, not this one.
const PROJECTS = window.FIELD_DATA.projects;
const SITES = window.FIELD_DATA.sites;

// ------------------------------------------------------------
(function () {
  const mapEl = document.getElementById('fieldmap');
  if (!mapEl || typeof L === 'undefined') return;

  const map = L.map(mapEl, { scrollWheelZoom: false, zoomSnap: 0.25 });
  // Esri light grey basemap: free, no API key needed
  const esri = 'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/';
  L.tileLayer(esri + 'World_Light_Gray_Base/MapServer/tile/{z}/{y}/{x}', {
    maxZoom: 16, attribution: 'Tiles &copy; Esri, HERE, Garmin, &copy; OpenStreetMap contributors'
  }).addTo(map);
  L.tileLayer(esri + 'World_Light_Gray_Reference/MapServer/tile/{z}/{y}/{x}', { maxZoom: 16 }).addTo(map);

  // Legend chips above the map
  const legend = document.querySelector('.map-legend');
  Object.entries(PROJECTS).forEach(([key, p]) => {
    const li = document.createElement('li');
    li.innerHTML = `<span style="background:${p.color}"></span>${p.name}`;
    legend.appendChild(li);
  });

  // Side card
  const card = {
    photo: document.querySelector('.site-photo'),
    tag: document.querySelector('.site-tag'),
    name: document.querySelector('.site-name'),
    where: document.querySelector('.site-where'),
    text: document.querySelector('.site-text')
  };

  const markers = [];
  function select(i, pan) {
    const s = SITES[i], p = PROJECTS[s.project];
    markers.forEach((m, j) => m.getElement() && m.getElement().classList.toggle('active', i === j));
    card.photo.innerHTML = '';
    const img = new Image();
    img.alt = 'Fieldwork at ' + s.name;
    img.onerror = () => { card.photo.textContent = 'Add ' + s.photo; };
    img.src = s.photo;
    card.photo.appendChild(img);
    card.photo.style.borderColor = p.color;
    card.tag.textContent = p.name;
    card.tag.style.background = p.color;
    card.name.textContent = s.name;
    card.where.textContent = `${s.region}, ${s.years}`;
    card.text.innerHTML = s.text;
    if (pan) map.panTo([s.lat, s.lng]);
  }

  SITES.forEach((s, i) => {
    const color = PROJECTS[s.project].color;
    const icon = L.divIcon({
      className: 'pin',
      html: `<span style="--pin:${color}"></span>`,
      iconSize: [26, 26], iconAnchor: [13, 13]
    });
    const m = L.marker([s.lat, s.lng], { icon, title: s.name, alt: s.name, keyboard: true }).addTo(map);
    m.bindTooltip(s.name, { direction: 'top', offset: [0, -12] });
    m.on('click', () => select(i, false));
    m.on('keypress', e => { if (e.originalEvent.key === 'Enter') select(i, false); });
    markers.push(m);
  });

  const bounds = L.latLngBounds(SITES.map(s => [s.lat, s.lng]));
  map.fitBounds(bounds, { padding: [40, 40] });
  // Re-fit once fonts and styles have loaded, in case the map's size changed
  window.addEventListener('load', () => { map.invalidateSize(); map.fitBounds(bounds, { padding: [40, 40] }); });
  select(0, false);
})();
