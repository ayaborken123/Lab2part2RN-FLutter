import React, { createContext, useState, useEffect, useContext } from "react";
import * as authService from "../services/auth-service";

export const AuthContext = createContext();

export const useAuth = () => {
  return useContext(AuthContext);
};

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);

  // Vérifier si l'utilisateur est connecté au démarrage
  useEffect(() => {
    checkUserStatus();
  }, []);

  const checkUserStatus = async () => {
    try {
      const currentUser = await authService.getCurrentUser();
      setUser(currentUser);
    } catch (error) {
      console.error("Vérification statut échouée:", error);
      setUser(null);
    } finally {
      setLoading(false);
    }
  };

  // Inscription
  const register = async (email, password, name) => {
    try {
      await authService.createAccount(email, password, name);
      const currentUser = await authService.getCurrentUser();
      setUser(currentUser);
      return { success: true };
    } catch (error) {
      console.error("Inscription échouée:", error);
      return { success: false, error };
    }
  };

  // Connexion
  const loginUser = async (email, password) => {
    try {
      await authService.login(email, password);
      const currentUser = await authService.getCurrentUser();
      setUser(currentUser);
      return { success: true };
    } catch (error) {
      console.error("Connexion échouée:", error);
      return { success: false, error };
    }
  };

  // Déconnexion
  const logoutUser = async () => {
    try {
      await authService.logout();
      setUser(null);
      return { success: true };
    } catch (error) {
      console.error("Déconnexion échouée:", error);
      return { success: false, error };
    }
  };

  const value = {
    user,
    loading,
    register,
    login: loginUser,
    logout: logoutUser,
    isAuthenticated: !!user,
  };

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
};