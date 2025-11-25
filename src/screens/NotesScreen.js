import React, { useState, useEffect } from "react";
import {
  View,
  Text,
  FlatList,
  StyleSheet,
  ActivityIndicator,
  TouchableOpacity,
  SafeAreaView,
} from "react-native";
import { getNotes } from "../services/note-service";
import NoteItem from "../components/NoteItem";
import AddNoteModal from "../components/AddNoteModal";
import EditNoteModal from "../components/EditNoteModal";
import { useAuth } from "../contexts/AuthContext";

const NotesScreen = ({ navigation }) => {
  const [notes, setNotes] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [addModalVisible, setAddModalVisible] = useState(false);
  const [editModalVisible, setEditModalVisible] = useState(false);
  const [selectedNote, setSelectedNote] = useState(null);

  const { user, logout } = useAuth();

  useEffect(() => {
    if (user) {
      fetchNotes();
    }
  }, [user]);

  const fetchNotes = async () => {
    if (!user) return;

    try {
      setLoading(true);
      setError(null);
      const fetchedNotes = await getNotes(user.$id);
      setNotes(fetchedNotes);
    } catch (err) {
      console.error("Erreur:", err);
      setError("Impossible de charger les notes");
    } finally {
      setLoading(false);
    }
  };

  const handleNoteAdded = (newNote) => {
    setNotes([newNote, ...notes]);
  };

  const handleNoteDeleted = (noteId) => {
    setNotes(notes.filter((note) => note.$id !== noteId));
  };

  const handleEditPress = (note) => {
    setSelectedNote(note);
    setEditModalVisible(true);
  };

  const handleNoteUpdated = (updatedNote) => {
    setNotes(
      notes.map((note) =>
        note.$id === updatedNote.$id ? updatedNote : note
      )
    );
  };

  const handleLogout = async () => {
    const result = await logout();
    if (result.success) {
      navigation.replace("Auth");
    }
  };

  // Composant pour afficher l'état vide
  const EmptyNotesView = () => (
    <View style={styles.emptyContainer}>
      <Text style={styles.emptyTitle}>📝</Text>
      <Text style={styles.emptyText}>Aucune note pour le moment</Text>
      <Text style={styles.emptySubtext}>
        Appuyez sur + pour créer votre première note
      </Text>
    </View>
  );

  if (loading && notes.length === 0) {
    return (
      <View style={styles.centered}>
        <ActivityIndicator size="large" color="#2196F3" />
      </View>
    );
  }

  return (
    <SafeAreaView style={styles.container}>
      <View style={styles.header}>
        <View>
          <Text style={styles.title}>Mes Notes</Text>
          <Text style={styles.subtitle}>
            Bienvenue, {user?.name || "Utilisateur"}
          </Text>
        </View>
        <View style={styles.headerButtons}>
          <TouchableOpacity
            style={styles.addButton}
            onPress={() => setAddModalVisible(true)}
          >
            <Text style={styles.addButtonText}>+ Ajouter</Text>
          </TouchableOpacity>
          <TouchableOpacity style={styles.logoutButton} onPress={handleLogout}>
            <Text style={styles.logoutButtonText}>Déconnexion</Text>
          </TouchableOpacity>
        </View>
      </View>

      {error && <Text style={styles.errorText}>{error}</Text>}

      {notes.length === 0 && !loading ? (
        <EmptyNotesView />
      ) : (
        <FlatList
          data={notes}
          keyExtractor={(item) => item.$id}
          renderItem={({ item }) => (
            <NoteItem
              note={item}
              onNoteDeleted={handleNoteDeleted}
              onEditPress={handleEditPress}
            />
          )}
          contentContainerStyle={styles.listContent}
          refreshing={loading}
          onRefresh={fetchNotes}
        />
      )}

      <AddNoteModal
        visible={addModalVisible}
        onClose={() => setAddModalVisible(false)}
        onNoteAdded={handleNoteAdded}
        userId={user?.$id}
      />

      <EditNoteModal
        visible={editModalVisible}
        onClose={() => {
          setEditModalVisible(false);
          setSelectedNote(null);
        }}
        onNoteUpdated={handleNoteUpdated}
        note={selectedNote}
      />
    </SafeAreaView>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: "#f5f5f5",
  },
  header: {
    flexDirection: "row",
    justifyContent: "space-between",
    alignItems: "center",
    padding: 16,
    backgroundColor: "white",
    borderBottomWidth: 1,
    borderBottomColor: "#e0e0e0",
    flexWrap: "wrap",
  },
  title: {
    fontSize: 28,
    fontWeight: "bold",
    color: "#333",
  },
  subtitle: {
    fontSize: 14,
    color: "#666",
    marginTop: 4,
  },
  headerButtons: {
    flexDirection: "row",
    alignItems: "center",
  },
  addButton: {
    backgroundColor: "#2196F3",
    paddingVertical: 8,
    paddingHorizontal: 16,
    borderRadius: 8,
    marginRight: 8,
  },
  addButtonText: {
    color: "white",
    fontWeight: "600",
    fontSize: 14,
  },
  logoutButton: {
    backgroundColor: "#f44336",
    paddingVertical: 8,
    paddingHorizontal: 16,
    borderRadius: 8,
  },
  logoutButtonText: {
    color: "white",
    fontWeight: "600",
    fontSize: 14,
  },
  listContent: {
    padding: 16,
  },
  centered: {
    flex: 1,
    justifyContent: "center",
    alignItems: "center",
  },
  emptyContainer: {
    flex: 1,
    justifyContent: "center",
    alignItems: "center",
    padding: 32,
  },
  emptyTitle: {
    fontSize: 80,
    marginBottom: 16,
  },
  emptyText: {
    fontSize: 20,
    fontWeight: "600",
    color: "#666",
    marginBottom: 8,
  },
  emptySubtext: {
    fontSize: 14,
    color: "#999",
    textAlign: "center",
  },
  errorText: {
    color: "#f44336",
    fontSize: 14,
    textAlign: "center",
    padding: 16,
    backgroundColor: "#ffebee",
  },
});

export default NotesScreen;