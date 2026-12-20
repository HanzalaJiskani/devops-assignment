import { describe, it, expect } from 'vitest'
import { render, screen, fireEvent } from '@testing-library/react'
import App, { STUDENT } from './App'

describe('App', () => {
  it('renders the heading', () => {
    render(<App />)
    expect(screen.getByRole('heading', { name: /containerized react app/i })).toBeInTheDocument()
  })

  it('shows student name and ID', () => {
    render(<App />)
    expect(screen.getByTestId('student')).toHaveTextContent(STUDENT.name)
    expect(screen.getByTestId('student')).toHaveTextContent(STUDENT.id)
  })

  it('increments the counter on click', () => {
    render(<App />)
    const btn = screen.getByRole('button')
    fireEvent.click(btn)
    fireEvent.click(btn)
    expect(btn).toHaveTextContent('Clicks: 2')
  })
})
