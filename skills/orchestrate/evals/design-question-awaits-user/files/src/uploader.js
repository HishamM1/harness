async function upload(file, api) {
  try {
    return await api.put(file.name, file.bytes);
  } catch (err) {
    return null;
  }
}

module.exports = { upload };
