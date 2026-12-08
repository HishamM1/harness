import { Router } from 'express';
import * as auth from './handlers/auth';
import * as household from './handlers/household';
import * as lists from './handlers/lists';
import * as me from './handlers/me';
import * as billing from './handlers/billing';
import { requireUser } from './middleware/requireUser';

export const routes = Router();

routes.post('/auth/code', auth.sendCode);
routes.post('/auth/verify', auth.verifyCode);
routes.post('/auth/sign-out', requireUser, auth.signOut);

routes.get('/me', requireUser, me.show);
routes.patch('/me', requireUser, me.update);

routes.get('/household', requireUser, household.show);
routes.post('/household/invites', requireUser, household.invite);
routes.delete('/household/members/:memberId', requireUser, household.removeMember);
routes.post('/household/leave', requireUser, household.leave);

routes.get('/lists', requireUser, lists.index);
routes.post('/lists', requireUser, lists.create);
routes.delete('/lists/:id', requireUser, lists.destroy);

routes.post('/billing/revenuecat-webhook', billing.revenuecatWebhook);
