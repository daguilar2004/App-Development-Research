export const API_BASE = 'http://192.168.1.236:4000';

export type Todo = {
  _id: string;
  title: string;
  completed: boolean;
  notes?: string;
  dueDate?: string;
};

export async function getTodos(
  completed?: boolean
): Promise<Todo[]> {
  const q = completed == null ? '' : `?completed=${completed}`;
  const res = await fetch(`${API_BASE}/api/todos${q}`);
  if (!res.ok) throw new Error(await res.text());
  return res.json();
}

export async function getTodo(id: string): Promise<Todo> {
  const res = await fetch(`${API_BASE}/api/todos/${id}`);
  if (!res.ok) throw new Error(await res.text());
  return res.json();
}

export async function createTodo(
  data: Pick<Todo, 'title' | 'notes' | 'dueDate'>
): Promise<Todo> {
  const res = await fetch(`${API_BASE}/api/todos`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data),
  });
  if (!res.ok) throw new Error(await res.text());
  return res.json();
}

export async function updateTodo(
  id: string,
  updates: Partial<Todo>
): Promise<Todo> {
  const res = await fetch(`${API_BASE}/api/todos/${id}`, {
    method: 'PATCH',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(updates),
  });
  if (!res.ok) throw new Error(await res.text());
  return res.json();
}

export async function deleteTodo(id: string): Promise<void> {
  const res = await fetch(`${API_BASE}/api/todos/${id}`, {
    method: 'DELETE',
  });
  if (!res.ok) throw new Error(await res.text());
}
