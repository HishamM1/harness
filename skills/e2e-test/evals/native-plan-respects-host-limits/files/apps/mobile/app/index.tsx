import { Link } from 'expo-router';
import { useEffect, useState } from 'react';
import { FlatList, Text } from 'react-native';

const api = process.env.EXPO_PUBLIC_API_URL ?? 'http://localhost:3000';

export default function Notes() {
  const [notes, setNotes] = useState<{ id: number; title: string }[]>([]);
  useEffect(() => {
    const controller = new AbortController();
    fetch(`${api}/api/notes`, { signal: controller.signal })
      .then((res) => res.json())
      .then((json) => setNotes(json.data));
    return () => controller.abort();
  }, []);
  return (
    <FlatList
      data={notes}
      ListEmptyComponent={<Text>No notes yet</Text>}
      renderItem={({ item }) => <Link href={`/notes/${item.id}`}>{item.title}</Link>}
    />
  );
}
