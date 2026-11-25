const api = import.meta.env.VITE_API_URL ?? 'http://localhost:3000';
const res = await fetch(`${api}/api/notes`);
const { data } = await res.json();
document.getElementById('notes').replaceChildren(
  ...data.map((note) => Object.assign(document.createElement('li'), { textContent: note.title })),
);
