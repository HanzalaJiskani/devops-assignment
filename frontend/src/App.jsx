import { useState } from 'react'
import './App.css'

export const STUDENT = {
  name: 'Hanzala Muhammad Jiskani',
  id: '24SP-008-CS',
  course: 'CNS 303 - Cloud Computing Fundamentals',
}

export default function App() {
  const [count, setCount] = useState(0)
  return (
    <main className="card">
      <h1>Containerized React App</h1>
      <p data-testid="student">{STUDENT.name} | {STUDENT.id}</p>
      <p>{STUDENT.course}</p>
      <p className="tag">Deployed via Jenkins CI/CD - v2</p>
      <button onClick={() => setCount((c) => c + 1)}>Clicks: {count}</button>
    </main>
  )
}
