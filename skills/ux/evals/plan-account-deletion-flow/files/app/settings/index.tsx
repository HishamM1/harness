import { ScrollView } from 'react-native';
import { router } from 'expo-router';
import { SettingsRow, SettingsSection } from '../../src/components/settings';
import { signOut } from '../../src/auth';

export default function SettingsScreen() {
  return (
    <ScrollView>
      <SettingsSection title="Account">
        <SettingsRow label="Name" onPress={() => router.push('/settings/name')} />
        <SettingsRow label="Email" onPress={() => router.push('/settings/email')} />
      </SettingsSection>
      <SettingsSection title="Household">
        <SettingsRow label="Members" onPress={() => router.push('/household/members')} />
        <SettingsRow label="Basket Plus" onPress={() => router.push('/settings/subscription')} />
      </SettingsSection>
      <SettingsSection title="Notifications">
        <SettingsRow label="Push notifications" onPress={() => router.push('/settings/notifications')} />
      </SettingsSection>
      <SettingsSection>
        <SettingsRow label="Sign out" destructive onPress={signOut} />
      </SettingsSection>
    </ScrollView>
  );
}
