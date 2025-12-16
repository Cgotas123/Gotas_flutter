import { useState } from 'react'
import { ChevronLeft, ChevronRight } from 'lucide-react'
import { 
  format, 
  startOfMonth, 
  endOfMonth, 
  startOfWeek, 
  endOfWeek, 
  addDays, 
  addMonths, 
  subMonths, 
  isSameMonth, 
  isSameDay,
  isToday 
} from 'date-fns'

const Calendar = ({ selectedDate, onDateSelect, events }) => {
  const [currentMonth, setCurrentMonth] = useState(new Date())

  const renderHeader = () => {
    return (
      <div className="flex items-center justify-between mb-6">
        <button
          onClick={() => setCurrentMonth(subMonths(currentMonth, 1))}
          className="p-2 hover:bg-purple-100 rounded-lg transition-colors"
        >
          <ChevronLeft className="w-5 h-5 text-purple-600" />
        </button>
        <h2 className="text-xl font-bold text-gray-800">
          {format(currentMonth, 'MMMM yyyy')}
        </h2>
        <button
          onClick={() => setCurrentMonth(addMonths(currentMonth, 1))}
          className="p-2 hover:bg-purple-100 rounded-lg transition-colors"
        >
          <ChevronRight className="w-5 h-5 text-purple-600" />
        </button>
      </div>
    )
  }

  const renderDays = () => {
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
    return (
      <div className="grid grid-cols-7 gap-2 mb-2">
        {days.map(day => (
          <div key={day} className="text-center font-semibold text-gray-600 text-sm py-2">
            {day}
          </div>
        ))}
      </div>
    )
  }

  const hasEvents = (date) => {
    return events.some(event => {
      const eventDate = new Date(event.date)
      return isSameDay(eventDate, date)
    })
  }

  const renderCells = () => {
    const monthStart = startOfMonth(currentMonth)
    const monthEnd = endOfMonth(monthStart)
    const startDate = startOfWeek(monthStart)
    const endDate = endOfWeek(monthEnd)

    const rows = []
    let days = []
    let day = startDate

    while (day <= endDate) {
      for (let i = 0; i < 7; i++) {
        const cloneDay = day
        const isCurrentMonth = isSameMonth(day, monthStart)
        const isSelected = isSameDay(day, selectedDate)
        const isTodayDate = isToday(day)
        const hasEventMarker = hasEvents(day)

        days.push(
          <div
            key={day}
            onClick={() => onDateSelect(cloneDay)}
            className={`
              relative min-h-[60px] p-2 rounded-xl cursor-pointer transition-all duration-200
              ${!isCurrentMonth ? 'text-gray-300' : 'text-gray-700'}
              ${isSelected ? 'bg-gradient-to-br from-purple-500 to-pink-500 text-white shadow-lg scale-105' : ''}
              ${!isSelected && isTodayDate ? 'bg-blue-100 ring-2 ring-blue-400' : ''}
              ${!isSelected && !isTodayDate ? 'hover:bg-purple-50 hover:scale-105' : ''}
            `}
          >
            <span className={`text-sm font-semibold ${isSelected ? 'text-white' : ''}`}>
              {format(day, 'd')}
            </span>
            {hasEventMarker && (
              <div className="flex gap-1 mt-1 flex-wrap">
                <div className={`w-2 h-2 rounded-full ${isSelected ? 'bg-white' : 'bg-purple-500'}`}></div>
              </div>
            )}
          </div>
        )
        day = addDays(day, 1)
      }
      rows.push(
        <div key={day} className="grid grid-cols-7 gap-2">
          {days}
        </div>
      )
      days = []
    }
    return <div className="space-y-2">{rows}</div>
  }

  return (
    <div>
      {renderHeader()}
      {renderDays()}
      {renderCells()}
    </div>
  )
}

export default Calendar
