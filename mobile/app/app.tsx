import { StatusBar } from "expo-status-bar";
import { useCallback, useEffect, useState } from "react";
import {
  ActivityIndicator,
  Alert,
  FlatList,
  KeyboardAvoidingView,
  Platform,
  StyleSheet,
  Text,
  TextInput,
  TouchableOpacity,
  View,
} from "react-native";
import { createTodo, deleteTodo, getTodos, updateTodo } from "./api";

type Todo = {
  _id: string;
  title: string;
  completed: boolean;
  notes?: string;
  dueDate?: string;
};

export default function App() {
  const [todos, setTodos] = useState<Todo[]>([]);
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string | null>(null);
  const [newTitle, setNewTitle] = useState<string>("");
  const [submitting, setSubmitting] = useState<boolean>(false);

  const load = useCallback(async (): Promise<void> => {
    setLoading(true);
    setError(null);
    try {
      const data = await getTodos();
      setTodos(data);
    } catch (e: any) {
      setError(e.message || "Failed to load todos");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  const addTodo = async (): Promise<void> => {
    const title = newTitle.trim();
    if (!title || submitting) return;
    setSubmitting(true);
    try {
      const created = await createTodo({ title });
      setTodos((prev) => [created, ...prev]);
      setNewTitle("");
    } catch (e: any) {
      Alert.alert("Error", e.message || "Failed to create todo");
    } finally {
      setSubmitting(false);
    }
  };

  const toggleComplete = async (item: Todo): Promise<void> => {
    try {
      const updated = await updateTodo(item._id, {
        completed: !item.completed,
      });
      setTodos((prev) =>
        prev.map((t) => (t._id === updated._id ? updated : t)),
      );
    } catch (e: any) {
      Alert.alert("Error", e.message || "Failed to update");
    }
  };

  const removeTodo = (item: Todo): void => {
    Alert.alert("Delete", `Delete "${item.title}"?`, [
      { text: "Cancel", style: "cancel" },
      {
        text: "Delete",
        style: "destructive",
        onPress: async () => {
          try {
            await deleteTodo(item._id);
            setTodos((prev) => prev.filter((t) => t._id !== item._id));
          } catch (e: any) {
            Alert.alert("Error", e.message || "Failed to delete");
          }
        },
      },
    ]);
  };

  const renderItem = ({ item }: { item: Todo }) => (
    <View style={styles.item}>
      <TouchableOpacity
        style={styles.checkbox}
        onPress={() => toggleComplete(item)}
      >
        <Text style={styles.checkboxText}>{item.completed ? "✓" : ""}</Text>
      </TouchableOpacity>

      <Text
        style={[styles.itemTitle, item.completed && styles.itemTitleDone]}
        numberOfLines={2}
      >
        {item.title}
      </Text>

      <TouchableOpacity
        style={styles.deleteBtn}
        onPress={() => removeTodo(item)}
      >
        <Text style={styles.deleteBtnText}>×</Text>
      </TouchableOpacity>
    </View>
  );

  return (
    <KeyboardAvoidingView
      style={styles.container}
      behavior={Platform.OS === "ios" ? "padding" : undefined}
      keyboardVerticalOffset={Platform.OS === "ios" ? 60 : 0}
    >
      <StatusBar style="light" />

      <View style={styles.header}>
        <Text style={styles.title}>Todos</Text>
      </View>

      <View style={styles.inputRow}>
        <TextInput
          style={styles.input}
          placeholder="New todo..."
          placeholderTextColor="#888"
          value={newTitle}
          onChangeText={setNewTitle}
          onSubmitEditing={addTodo}
          returnKeyType="done"
          editable={!submitting}
        />
        <TouchableOpacity
          style={[styles.addBtn, submitting && styles.addBtnDisabled]}
          onPress={addTodo}
          disabled={submitting || !newTitle.trim()}
        >
          <Text style={styles.addBtnText}>Add</Text>
        </TouchableOpacity>
      </View>

      {error ? (
        <View style={styles.errorBox}>
          <Text style={styles.errorText}>{error}</Text>
          <TouchableOpacity onPress={load}>
            <Text style={styles.retryText}>Retry</Text>
          </TouchableOpacity>
        </View>
      ) : loading ? (
        <ActivityIndicator size="large" color="#e94560" style={styles.loader} />
      ) : (
        <FlatList
          data={todos}
          keyExtractor={(t) => t._id}
          renderItem={renderItem}
          contentContainerStyle={styles.list}
          ListEmptyComponent={
            <Text style={styles.empty}>No todos yet. Add one above.</Text>
          }
        />
      )}
    </KeyboardAvoidingView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: "#1a1a2e",
  },
  header: {
    paddingTop: 56,
    paddingHorizontal: 20,
    paddingBottom: 16,
    backgroundColor: "#16213e",
  },
  title: {
    fontSize: 28,
    fontWeight: "700",
    color: "#eee",
  },
  inputRow: {
    flexDirection: "row",
    padding: 16,
    gap: 12,
    backgroundColor: "#16213e",
  },
  input: {
    flex: 1,
    backgroundColor: "#1a1a2e",
    borderRadius: 10,
    paddingHorizontal: 16,
    paddingVertical: 12,
    fontSize: 16,
    color: "#fff",
  },
  addBtn: {
    backgroundColor: "#e94560",
    paddingHorizontal: 20,
    justifyContent: "center",
    borderRadius: 10,
  },
  addBtnDisabled: {
    opacity: 0.6,
  },
  addBtnText: {
    color: "#fff",
    fontWeight: "600",
    fontSize: 16,
  },
  list: {
    padding: 16,
    paddingBottom: 40,
  },
  item: {
    flexDirection: "row",
    alignItems: "center",
    backgroundColor: "#16213e",
    borderRadius: 12,
    padding: 14,
    marginBottom: 10,
  },
  checkbox: {
    width: 28,
    height: 28,
    borderRadius: 14,
    borderWidth: 2,
    borderColor: "#e94560",
    marginRight: 12,
    alignItems: "center",
    justifyContent: "center",
  },
  checkboxText: {
    color: "#e94560",
    fontSize: 16,
    fontWeight: "700",
  },
  itemTitle: {
    flex: 1,
    fontSize: 16,
    color: "#eee",
  },
  itemTitleDone: {
    textDecorationLine: "line-through",
    color: "#888",
  },
  deleteBtn: {
    padding: 8,
  },
  deleteBtnText: {
    color: "#e94560",
    fontSize: 24,
    fontWeight: "300",
  },
  loader: {
    marginTop: 48,
  },
  empty: {
    color: "#888",
    textAlign: "center",
    marginTop: 32,
    fontSize: 16,
  },
  errorBox: {
    margin: 20,
    padding: 16,
    backgroundColor: "#2d1f2d",
    borderRadius: 12,
    alignItems: "center",
  },
  errorText: {
    color: "#e94560",
    marginBottom: 8,
  },
  retryText: {
    color: "#0f3460",
    fontWeight: "600",
  },
});
