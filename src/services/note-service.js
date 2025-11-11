import { Databases, ID, Query } from "appwrite";
import client from "./appwrite-config";
import { APPWRITE_DATABASE_ID, APPWRITE_COLLECTION_ID } from "@env";

const databases = new Databases(client);

export const getNotes = async (userId = null) => {
  try {
    console.log("getNotes: using DB:", APPWRITE_DATABASE_ID, "COL:", APPWRITE_COLLECTION_ID);

    // Première tentative: sans queries
    let response = await databases.listDocuments(APPWRITE_DATABASE_ID, APPWRITE_COLLECTION_ID);
    console.log("listDocuments response raw:", response);

    let docs = response.documents || [];

    // Si userId fourni, filtre localement
    if (userId) {
      docs = docs.filter(d => (d.userId || d.data?.userId) === userId);
    }

    // Tri local par métadonnée $createdAt si present
    docs.sort((a, b) => {
      const ta = new Date(a.$createdAt || a.createdAt || 0).getTime();
      const tb = new Date(b.$createdAt || b.createdAt || 0).getTime();
      return tb - ta;
    });

    return docs;
  } catch (error) {
    // Log détaillé de l'erreur pour diagnostic
    console.error("getNotes caught error:", error);
    // certains objets Appwrite ont error.response ou .message
    try {
      console.error("error.response:", error?.response || "no response");
      console.error("error.message:", error?.message || "no message");
      console.error("error.code/trace:", JSON.stringify(error, Object.getOwnPropertyNames(error)));
    } catch (e) {
      console.error("failed to stringify error:", e);
    }
    throw error;
  }
};

export const createNote = async (data) => {
  try {
    const noteData = {
      title: data.title,
      content: data.content,
      userId: data.userId,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    };

    console.log("Creating note with data:", noteData);
    console.log("DB:", APPWRITE_DATABASE_ID, "Collection:", APPWRITE_COLLECTION_ID);

    const response = await databases.createDocument(
      APPWRITE_DATABASE_ID,
      APPWRITE_COLLECTION_ID,
      ID.unique(),
      noteData
    );

    console.log("createNote response:", response);
    return response;
  } catch (error) {
    console.error("createNote error:", error);
    console.error("Error details:", JSON.stringify(error, Object.getOwnPropertyNames(error)));
    throw error;
  }
};

export const updateNote = async (noteId, data) => {
  try {
    const noteData = {
      title: data.title,
      content: data.content,
      updatedAt: new Date().toISOString()
    };
    
    console.log("Updating note:", noteId, "with data:", noteData);
    console.log("DB:", APPWRITE_DATABASE_ID, "Collection:", APPWRITE_COLLECTION_ID);
    
    const response = await databases.updateDocument(
      APPWRITE_DATABASE_ID, 
      APPWRITE_COLLECTION_ID, 
      noteId, 
      noteData
    );
    
    console.log("updateNote response:", response);
    return response;
  } catch (error) {
    console.error("updateNote error:", error);
    console.error("Error details:", JSON.stringify(error, Object.getOwnPropertyNames(error)));
    throw error;
  }
};

export const deleteNote = async (noteId) => {
  try {
    console.log("Deleting note:", noteId);
    console.log("DB:", APPWRITE_DATABASE_ID, "Collection:", APPWRITE_COLLECTION_ID);
    
    const response = await databases.deleteDocument(
      APPWRITE_DATABASE_ID, 
      APPWRITE_COLLECTION_ID, 
      noteId
    );
    
    console.log("deleteNote response:", response);
    return true;
  } catch (error) {
    console.error("deleteNote error:", error);
    console.error("Error details:", JSON.stringify(error, Object.getOwnPropertyNames(error)));
    throw error;
  }
};