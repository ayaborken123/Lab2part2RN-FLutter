import { Client } from "appwrite";
import { APPWRITE_ENDPOINT, APPWRITE_PROJECT_ID, APPWRITE_DATABASE_ID, APPWRITE_COLLECTION_ID } from "@env";

console.log("APPWRITE_ENDPOINT =", APPWRITE_ENDPOINT);
console.log("APPWRITE_PROJECT_ID =", APPWRITE_PROJECT_ID);
console.log("APPWRITE_DATABASE_ID =", APPWRITE_DATABASE_ID);
console.log("APPWRITE_COLLECTION_ID =", APPWRITE_COLLECTION_ID);

const client = new Client();
client.setEndpoint(APPWRITE_ENDPOINT).setProject(APPWRITE_PROJECT_ID);

export default client;