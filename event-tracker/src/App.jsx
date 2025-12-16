import { useState, useEffect } from 'react'
import Calendar from './components/Calendar'
import EventList from './components/EventList'
import AddEventModal from './components/AddEventModal'
import ReminderNotification from './components/ReminderNotification'
import { Calendar as CalendarIcon, Plus } from 'lucide-react'

function App() {
  const [events, setEvents] = useState([])
  const [selectedDate, setSelectedDate] = useState(new Date())
  const [isModalOpen, setIsModalOpen] = useState(false)
  const [currentReminder, setCurrentReminder] = useState(null)

  // Load events from localStorage
  useEffect(() => {
    const savedEvents = localStorage.getItem('events')
    if (savedEvents) {
      setEvents(JSON.parse(savedEvents))
    }
  }, [])

  // Save events to localStorage
  useEffect(() => {
    localStorage.setItem('events', JSON.stringify(events))
  }, [events])

  // Check for reminders every minute
  useEffect(() => {
    const checkReminders = () => {
      const now = new Date()
      const today = now.toDateString()
      
      events.forEach(event => {
        const eventDate = new Date(event.date)
        const eventDateString = eventDate.toDateString()
        
        // Check if event is today and hasn't been reminded yet
        if (eventDateString === today && !event.reminded) {
          setCurrentReminder(event)
          // Mark as reminded
          setEvents(prevEvents =>
            prevEvents.map(e =>
              e.id === event.id ? { ...e, reminded: true } : e
            )
          )
        }
      })
    }

    // Check immediately and then every minute
    checkReminders()
    const interval = setInterval(checkReminders, 60000)

    return () => clearInterval(interval)
  }, [events])

  // Reset reminded status at midnight
  useEffect(() => {
    const resetReminders = () => {
      const now = new Date()
      const midnight = new Date(now)
      midnight.setHours(24, 0, 0, 0)
      const timeUntilMidnight = midnight - now

      setTimeout(() => {
        setEvents(prevEvents =>
          prevEvents.map(e => ({ ...e, reminded: false }))
        )
        // Set up next midnight reset
        resetReminders()
      }, timeUntilMidnight)
    }

    resetReminders()
  }, [])

  const addEvent = (eventData) => {
    const newEvent = {
      id: Date.now(),
      ...eventData,
      reminded: false
    }
    setEvents([...events, newEvent])
  }

  const deleteEvent = (id) => {
    setEvents(events.filter(event => event.id !== id))
  }

  const getEventsForDate = (date) => {
    return events.filter(event => {
      const eventDate = new Date(event.date)
      return eventDate.toDateString() === date.toDateString()
    })
  }

  return (
    <div className="min-h-screen py-8 px-4">
      <div className="max-w-7xl mx-auto">
        {/* Header */}
        <div className="text-center mb-8 animate-fade-in">
          <div className="flex items-center justify-center gap-3 mb-3">
            <div className="bg-gradient-to-r from-purple-500 to-pink-500 p-3 rounded-2xl shadow-lg animate-bounce-subtle">
              <CalendarIcon className="w-8 h-8 text-white" />
            </div>
            <h1 className="text-5xl font-bold bg-gradient-to-r from-purple-600 to-pink-600 bg-clip-text text-transparent">
              Event Tracker
            </h1>
          </div>
          <p className="text-gray-600 text-lg">Never miss an important date again! 📅</p>
        </div>

        {/* Main Content */}
        <div className="grid lg:grid-cols-3 gap-6 animate-slide-up">
          {/* Calendar Section */}
          <div className="lg:col-span-2">
            <div className="glass-card p-6">
              <div className="flex justify-between items-center mb-6">
                <h2 className="text-2xl font-bold text-gray-800">Calendar</h2>
                <button
                  onClick={() => setIsModalOpen(true)}
                  className="btn-primary flex items-center gap-2"
                >
                  <Plus className="w-5 h-5" />
                  Add Event
                </button>
              </div>
              <Calendar
                selectedDate={selectedDate}
                onDateSelect={setSelectedDate}
                events={events}
              />
            </div>
          </div>

          {/* Events List Section */}
          <div className="lg:col-span-1">
            <EventList
              selectedDate={selectedDate}
              events={getEventsForDate(selectedDate)}
              onDeleteEvent={deleteEvent}
            />
          </div>
        </div>

        {/* Add Event Modal */}
        {isModalOpen && (
          <AddEventModal
            onClose={() => setIsModalOpen(false)}
            onAddEvent={addEvent}
            selectedDate={selectedDate}
          />
        )}

        {/* Reminder Notification */}
        {currentReminder && (
          <ReminderNotification
            event={currentReminder}
            onClose={() => setCurrentReminder(null)}
          />
        )}
      </div>
    </div>
  )
}

export default App
