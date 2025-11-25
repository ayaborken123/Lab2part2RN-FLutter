import { Account, ID } from "appwrite";
import client from "./appwrite-config";

const account = new Account(client);

// Créer un nouveau compte
export const createAccount = async (email, password, name) => {
  try {
    const userAccount = await account.create(
      ID.unique(),
      email,
      password,
      name
    );

    if (userAccount) {
      // Connecter automatiquement après l'inscription
      return await login(email, password);
    }
  } catch (error) {
    console.error("Erreur création compte:", error);
    throw error;
  }
};

// Se connecter
export const login = async (email, password) => {
  try {
    return await account.createEmailPasswordSession(email, password);
  } catch (error) {
    console.error("Erreur connexion:", error);
    throw error;
  }
};

// Obtenir l'utilisateur actuel
export const getCurrentUser = async () => {
  try {
    return await account.get();
  } catch (error) {
    console.error("Erreur utilisateur actuel:", error);
    return null;
  }
};

// Se déconnecter
export const logout = async () => {
  try {
    return await account.deleteSession("current");
  } catch (error) {
    console.error("Erreur déconnexion:", error);
    throw error;
  }
};