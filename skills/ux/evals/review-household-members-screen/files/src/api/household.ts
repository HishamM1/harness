import { api } from './client';

export type Member = {
  id: string;
  name: string;
  email: string;
  role: 'owner' | 'member';
};

export type Household = {
  id: string;
  name: string;
  members: Member[];
  pendingInvites: { id: string; email: string; expiresAt: string }[];
  me: { id: string; role: 'owner' | 'member' };
};

export const getHousehold = () => api.get<Household>('/household');

export const inviteMember = (email: string) => api.post('/household/invites', { email });

export const removeMember = (memberId: string) => api.delete(`/household/members/${memberId}`);
