# Idempotent seed — safe to run multiple times
[
  { name: "Alice", email: "alice@example.com", pin: "1234", balance: 1000.00 },
  { name: "Bob",   email: "bob@example.com",   pin: "5678", balance: 500.00  }
].each do |attrs|
  user = User.find_or_initialize_by(email: attrs[:email])
  user.name    = attrs[:name]
  user.pin     = attrs[:pin]
  user.balance = attrs[:balance]
  user.save!
  puts "Seeded user: #{user.name} (#{user.email}) — balance: #{user.balance}"
end
