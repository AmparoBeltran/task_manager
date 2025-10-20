Task.destroy_all

tasks = [
  { title: "Set up project", description: "Initialize repo and install dependencies" },
  { title: "Scaffold tasks", description: "Generate Task CRUD with title and description" },
  { title: "Wire routes", description: "Set root to tasks index" },
  { title: "Migrate DB", description: "Run migrations to create tables" },
  { title: "Review UI", description: "Open app and verify list renders" }
]

tasks.each do |attrs|
  Task.create!(attrs)
end

puts "Seeded #{Task.count} tasks"
