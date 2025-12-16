import { format } from 'date-fns'
import { Trash2, Calendar, Clock } from 'lucide-react'

const EventList = ({ selectedDate, events, onDeleteEvent }) => {
  return (
    <div className="glass-card p-6 sticky top-4">
      <h2 className="text-2xl font-bold text-gray-800 mb-4">
        Events for {format(selectedDate, 'MMM dd, yyyy')}
      </h2>
      
      {events.length === 0 ? (
        <div className="text-center py-12">
          <Calendar className="w-16 h-16 text-gray-300 mx-auto mb-3" />
          <p className="text-gray-400 text-lg">No events scheduled</p>
          <p className="text-gray-400 text-sm mt-1">Add an event to get started!</p>
        </div>
      ) : (
        <div className="space-y-3 max-h-[600px] overflow-y-auto">
          {events.map(event => (
            <div
              key={event.id}
              className="bg-gradient-to-r from-purple-50 to-pink-50 p-4 rounded-xl border border-purple-200 hover:shadow-lg transition-all duration-200 animate-fade-in"
            >
              <div className="flex justify-between items-start">
                <div className="flex-1">
                  <h3 className="font-bold text-gray-800 text-lg mb-2">
                    {event.title}
                  </h3>
                  {event.description && (
                    <p className="text-gray-600 text-sm mb-2">
                      {event.description}
                    </p>
                  )}
                  <div className="flex items-center gap-4 text-xs text-gray-500">
                    <div className="flex items-center gap-1">
                      <Calendar className="w-3 h-3" />
                      <span>{format(new Date(event.date), 'MMM dd, yyyy')}</span>
                    </div>
                    {event.time && (
                      <div className="flex items-center gap-1">
                        <Clock className="w-3 h-3" />
                        <span>{event.time}</span>
                      </div>
                    )}
                  </div>
                </div>
                <button
                  onClick={() => onDeleteEvent(event.id)}
                  className="ml-2 p-2 text-red-500 hover:bg-red-100 rounded-lg transition-colors"
                  title="Delete event"
                >
                  <Trash2 className="w-4 h-4" />
                </button>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

export default EventList
