import { Navigate } from 'react-router-dom';
import { useAuth, homeFor } from './AuthProvider';

// Site root: a logged-in user lands straight on their dashboard; visitors see the home page.
export function HomeIndex({ home }) {
  const { user } = useAuth();
  return user ? <Navigate to={homeFor(user.role)} replace /> : home;
}
