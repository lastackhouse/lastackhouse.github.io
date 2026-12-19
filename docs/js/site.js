// Small helpers used on every page. You shouldn't need to edit this file.

// Year in the footer
document.querySelectorAll('[data-year]').forEach(el => el.textContent = new Date().getFullYear());

// Research page: fire / water / forest filter
const filter = document.querySelector('.filter');
if (filter) {
  const buttons = filter.querySelectorAll('button');
  const projects = document.querySelectorAll('.project');
  const note = document.querySelector('.element-note');
  const notes = {
    all: 'Showing every project. Pick fire, water or forest to narrow it down.',
    fire: 'Fire: how wildfire reshapes forests and the streams beneath them.',
    water: 'Water: rivers, streams and the temperatures that fish depend on.',
    forest: 'Forest: riparian vegetation, measured one lidar point at a time.'
  };

  function show(el) {
    buttons.forEach(b => b.setAttribute('aria-pressed', b.dataset.filter === el));
    projects.forEach(p => {
      p.hidden = el !== 'all' && !p.dataset.elements.split(' ').includes(el);
    });
    document.body.dataset.element = el;
    if (note) note.textContent = notes[el];
  }

  buttons.forEach(b => b.addEventListener('click', () => {
    show(b.dataset.filter);
    history.replaceState(null, '', b.dataset.filter === 'all' ? location.pathname : '#' + b.dataset.filter);
  }));

  const fromLink = location.hash.slice(1);
  show(notes[fromLink] ? fromLink : 'all');
}

// Videos play only when clicked
document.querySelectorAll('.player').forEach(player => {
  const video = player.querySelector('video');
  const button = player.querySelector('.play-btn');
  button.addEventListener('click', () => {
    player.classList.add('playing');
    video.controls = true;
    video.play();
  });
  video.addEventListener('ended', () => {
    player.classList.remove('playing');
    video.controls = false;
  });
});
