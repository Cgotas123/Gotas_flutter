import { useEffect } from 'react'
import { Bell, X } from 'lucide-react'
import { format } from 'date-fns'

const ReminderNotification = ({ event, onClose }) => {
  useEffect(() => {
    // Request notification permission
    if ('Notification' in window && Notification.permission === 'default') {
      Notification.requestPermission()
    }

    // Show browser notification if permission granted
    if ('Notification' in window && Notification.permission === 'granted') {
      new Notification('Event Reminder! 🔔', {
        body: `${event.title} is today!`,
        icon: '/calendar.svg',
        badge: '/calendar.svg'
      })
    }

    // Auto close after 10 seconds
    const timer = setTimeout(() => {
      onClose()
    }, 10000)

    return () => clearTimeout(timer)
  }, [event, onClose])

  return (
    <div className="fixed top-4 right-4 z-50 animate-slide-up">
      <div className="glass-card p-4 max-w-sm shadow-2xl border-2 border-purple-300">
        <div className="flex items-start gap-3">
          <div className="bg-gradient-to-r from-purple-500 to-pink-500 p-2 rounded-lg animate-bounce-subtle">
            <Bell className="w-6 h-6 text-white" />
          </div>
          <div className="flex-1">
            <h3 className="font-bold text-gray-800 mb-1">Event Reminder! 🔔</h3>
            <p className="text-gray-700 font-semibold">{event.title}</p>
            {event.description && (
              <p className="text-gray-600 text-sm mt-1">{event.description}</p>
            )}
            <p className="text-gray-500 text-xs mt-2">
              {format(new Date(event.date), 'MMMM dd, yyyy')}
              {event.time && ` at ${event.time}`}
            </p>
          </div>
          <button
            onClick={onClose}
            className="p-1 hover:bg-gray-100 rounded-lg transition-colors"
          >
            <X className="w-4 h-4 text-gray-500" />
          </button>
        </div>
      </div>
    </div>
  )
}

export default ReminderNotification
