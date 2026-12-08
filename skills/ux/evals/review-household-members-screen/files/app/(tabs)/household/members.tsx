import { useEffect, useState } from 'react';
import { Alert, FlatList, Pressable, Text, TextInput, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import * as Contacts from 'expo-contacts';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { getHousehold, inviteMember, removeMember } from '../../../src/api/household';

export default function MembersScreen() {
  const queryClient = useQueryClient();
  const [email, setEmail] = useState('');
  const { data, error } = useQuery({ queryKey: ['household'], queryFn: getHousehold });

  useEffect(() => {
    Contacts.requestPermissionsAsync();
  }, []);

  const invite = useMutation({
    mutationFn: () => inviteMember(email),
    onSuccess: () => {
      setEmail('');
      queryClient.invalidateQueries({ queryKey: ['household'] });
    },
    onError: (e) => Alert.alert('Error', String(e)),
  });

  const remove = useMutation({
    mutationFn: (id: string) => removeMember(id),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['household'] }),
    onError: (e) => Alert.alert('Error', String(e)),
  });

  if (error) {
    Alert.alert('Error', String(error));
  }

  if (!data) {
    return null;
  }

  return (
    <View style={{ flex: 1, padding: 16 }}>
      <Text style={{ fontSize: 22, fontWeight: '600' }}>{data.name}</Text>

      <FlatList
        data={data.members}
        keyExtractor={(m) => m.id}
        renderItem={({ item }) => (
          <View style={{ flexDirection: 'row', alignItems: 'center', paddingVertical: 12 }}>
            <View style={{ flex: 1 }}>
              <Text numberOfLines={1}>{item.name}</Text>
              <Text style={{ color: '#999', fontSize: 12 }}>{item.email}</Text>
            </View>
            <Pressable onPress={() => remove.mutate(item.id)} style={{ padding: 4 }}>
              <Ionicons name="trash" size={18} color="red" />
            </Pressable>
          </View>
        )}
      />

      <View style={{ flexDirection: 'row', gap: 8 }}>
        <TextInput
          value={email}
          onChangeText={setEmail}
          placeholder="Email"
          style={{ flex: 1, borderWidth: 1, borderColor: '#ddd', padding: 8 }}
        />
        <Pressable onPress={() => invite.mutate()} style={{ backgroundColor: '#2f6fed', padding: 10 }}>
          <Text style={{ color: 'white' }}>Submit</Text>
        </Pressable>
      </View>
    </View>
  );
}
