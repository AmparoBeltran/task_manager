# 🚀 Hotwire Task Manager - Real-Time Collaborative Task Management

**A Rails 7 application demonstrating Hotwire technologies with Turbo Frames and Turbo Streams for seamless inline editing and real-time collaboration.**

## 🎯 Core Feature: "Quick Status"

Users can edit task status directly from the task list with **zero page navigation**. Status changes appear inline and update in real-time for all connected users, creating a truly collaborative experience.

### ✨ Key Technical Achievements

- **Zero-Navigation Inline Editing** using Turbo Frames
- **Real-Time WebSocket Updates** using Turbo Streams  
- **Seamless UX** without custom JavaScript
- **Multi-User Collaboration** with instant synchronization

## 🛠 Tech Stack

- **Rails 7.1.5**
- **Ruby 3.2.2**
- **PostgreSQL**
- **Hotwire** - Turbo Frames + Turbo Streams

## 🎬 User Experience

1. **Click "Edit"** next to any task's status
2. **Dropdown form appears** instantly in the same spot
3. **Select new status** and click "Save"
4. **Status updates immediately** without page reload
5. **All other users see the change** in real-time via WebSocket

## 🔧 Technical Deep Dive

### A. Turbo Frames (Inline Editing)

**Frame ID Matching Strategy:**
```ruby
# Each task gets a unique frame ID
dom_id(task, :status) # => "status_task_5"
```

**How it works:**
- Display and edit forms share the same Turbo Frame ID
- Clicking "Edit" loads the form into the existing frame
- No page navigation, no URL changes, seamless experience
- Cancel button restores the original display

**Key Files:**
- `app/views/tasks/_status_display.html.erb` - Status display with edit link
- `app/views/tasks/_edit_status.html.erb` - Inline edit form

### B. Turbo Streams (Real-Time Updates)

**One-Line Broadcasting Setup:**
```ruby
# app/models/task.rb
class Task < ApplicationRecord
  broadcasts_to ->(task) { "tasks" }
end
```

**WebSocket Subscription:**
```erb
<!-- app/views/tasks/index.html.erb -->
<%= turbo_stream_from "tasks" %>
```

**The Magic:**
- When any task changes, all connected clients receive updates instantly
- No polling, no manual refresh needed
- Works across multiple browser windows/tabs
- Automatic DOM updates via Turbo Streams

### C. Controller Pattern for Turbo

**Why Partials Instead of Full Views:**
```ruby
# app/controllers/tasks_controller.rb
def edit
  @task = Task.find(params[:id])
  render partial: "edit_status", locals: { task: @task }
end

def update
  @task = Task.find(params[:id])
  
  if @task.update(task_params)
    render partial: "status_display", locals: { task: @task }
  else
    render partial: "edit_status", locals: { task: @task }, status: :unprocessable_entity
  end
end
```

**Turbo Frame requests expect only frame content, not full pages.** This pattern ensures:
- Fast frame swapping
- No layout wrapper conflicts
- Proper error handling with HTTP status codes

## 🚀 Quick Start

### Prerequisites
- Ruby 3.2.2
- PostgreSQL
- Node.js & Yarn

### Installation

```bash
# Clone and navigate to project
cd hotwire_task_manager_app

# Install Ruby dependencies
bundle install

# Install JavaScript dependencies  
yarn install

# Setup database
rails db:create
rails db:migrate

# Start the application
bin/dev
```

Visit `http://localhost:3000` and start creating tasks!

### Testing Real-Time Features

1. Open two browser windows to `http://localhost:3000`
2. In one window, edit a task's status
3. Watch the other window update automatically! 🎉

## 🧠 Technical Decisions Explained

### Why String Column for Status?
- **Flexibility**: Easy to add new statuses without migrations
- **Simplicity**: No enum complexity for this demo

### Why Partials for Turbo Frame Responses?
- **Performance**: Only frame content, no layout overhead
- **Compatibility**: Turbo Frames expect targeted HTML
- **Maintainability**: Reusable partials across actions

### How Frame ID Matching Works
```ruby
# Both display and edit use the same ID
dom_id(task, :status) # Always generates "status_task_5"

# This ensures Turbo knows which frame to replace
<%= turbo_frame_tag dom_id(task, :status) do %>
  <!-- content -->
<% end %>
```

### Why `local: false` in form_with?
```erb
<%= form_with model: task, local: false do |form| %>
```
- **Enables AJAX submission** instead of full page reload
- **Turbo handles the AJAX** automatically
- **Essential for frame swapping** workflow

## 📁 Files Modified/Created

### Database
- `db/migrate/[timestamp]_add_status_to_tasks.rb` - Added status column

### Model
- `app/models/task.rb` - Added `broadcasts_to` for real-time updates

### Controller  
- `app/controllers/tasks_controller.rb` - Updated edit, update, show for Turbo Frames

### Views
- `app/views/tasks/index.html.erb` - Added `turbo_stream_from` subscription
- `app/views/tasks/_task.html.erb` - Updated to use status_display partial
- `app/views/tasks/_status_display.html.erb` - Created status display partial
- `app/views/tasks/_edit_status.html.erb` - Created inline edit form partial

## 💡 Code Examples

### The One-Line Broadcasting Setup
```ruby
# app/models/task.rb
class Task < ApplicationRecord
  broadcasts_to ->(task) { "tasks" }
end
```
**What this does:** Automatically broadcasts any task changes to the "tasks" WebSocket stream, enabling real-time updates across all connected clients.

### The Frame Matching Pattern
```erb
<!-- Both partials use identical frame IDs -->
<%= turbo_frame_tag dom_id(task, :status) do %>
  <!-- Display or Edit content -->
<% end %>
```
**Why this works:** Turbo matches frames by ID, enabling seamless content swapping without page navigation.

### The Controller Partial Rendering Pattern
```ruby
def update
  if @task.update(task_params)
    render partial: "status_display", locals: { task: @task }
  else
    render partial: "edit_status", locals: { task: @task }, status: :unprocessable_entity
  end
end
```
**The pattern:** Success renders display partial, failure re-renders form with errors. Both responses target the same Turbo Frame.

## 🔮 Future Enhancements

- **Additional Status Options**: "Blocked", "Review", "Archived"
- **Status Change Notifications**: Email/Slack alerts on status updates
- **Task Assignment**: Assign tasks to team members with real-time updates
- **Real-Time Task Creation**: See new tasks appear instantly across all clients
- **Status History**: Track status changes over time
- **Bulk Status Updates**: Select multiple tasks and update status together