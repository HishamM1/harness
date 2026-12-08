function createQueue() {
  const items = [];
  return {
    push: (item) => items.push(item),
    drain: () => items.splice(0, items.length),
  };
}

module.exports = { createQueue };
