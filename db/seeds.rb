# db/seeds.rb

puts "Cleaning database..."
Review.destroy_all
Loan.destroy_all
Book.destroy_all
Author.destroy_all
Category.destroy_all
User.destroy_all

puts "Creating users..."

# Admin kullanıcı
admin = User.create!(
  email: 'admin@library.com',
  password: '123456',
  name: 'Admin User',
  role: :admin,
  membership_date: 2.years.ago
)

# Kütüphaneci
librarian = User.create!(
  email: 'librarian@library.com',
  password: '123456',
  name: 'Kütüphaneci Ahmet',
  role: :librarian,
  membership_date: 1.year.ago
)

# Normal üyeler
member1 = User.create!(
  email: 'member1@example.com',
  password: '123456',
  name: 'Ayşe Yılmaz',
  role: :member,
  penalty_points: 0,
  membership_date: 6.months.ago
)

member2 = User.create!(
  email: 'member2@example.com',
  password: '123456',
  name: 'Mehmet Demir',
  role: :member,
  penalty_points: 15,
  membership_date: 3.months.ago
)

member3 = User.create!(
  email: 'member3@example.com',
  password: '123456',
  name: 'Fatma Kaya',
  role: :member,
  penalty_points: 35, # Ödünç alamaz
  membership_date: 1.month.ago
)

puts "Created #{User.count} users"

puts "Creating categories..."

categories = {
  'Roman' => 'Kurgu eserler ve romanlar',
  'Bilim Kurgu' => 'Bilim kurgu ve fantastik eserler',
  'Tarih' => 'Tarih ve biyografi kitapları',
  'Felsefe' => 'Felsefe ve düşünce kitapları',
  'Çocuk' => 'Çocuk kitapları',
  'Bilim' => 'Bilim ve teknoloji kitapları'
}

category_objects = categories.map do |name, desc|
  Category.create!(name: name, description: desc)
end

puts "Created #{Category.count} categories"

puts "Creating authors..."

authors_data = [
  { name: 'Orhan Pamuk', biography: 'Nobel ödüllü Türk yazar' },
  { name: 'Sabahattin Ali', biography: 'Türk edebiyatının önemli isimlerinden' },
  { name: 'Zülfü Livaneli', biography: 'Yazar, besteci ve siyasetçi' },
  { name: 'Ahmet Ümit', biography: 'Polisiye roman yazarı' },
  { name: 'Elif Şafak', biography: 'Uluslararası üne sahip Türk yazar' },
  { name: 'Isaac Asimov', biography: 'Ünlü bilim kurgu yazarı' },
  { name: 'Carl Sagan', biography: 'Astronom ve bilim yazarı' },
  { name: 'Yuval Noah Harari', biography: 'Tarihçi ve yazar' }
]

authors = authors_data.map do |data|
  Author.create!(data)
end

puts "Created #{Author.count} authors"

puts "Creating books..."

books_data = [
  # Roman kategorisi
  { title: 'Kar', author: authors[0], category: category_objects[0], 
    description: 'Kars\'ta geçen bir aşk ve siyaset hikayesi', 
    publication_year: 2002, stock_count: 5 },
  { title: 'Kürk Mantolu Madonna', author: authors[1], category: category_objects[0],
    description: 'Bir aşk hikayesi', 
    publication_year: 1943, stock_count: 3 },
  { title: 'İnce Memed', author: authors[2], category: category_objects[0],
    description: 'Çukurova\'da geçen destan', 
    publication_year: 1955, stock_count: 2 },
  { title: 'Beyoğlu Rapsodisi', author: authors[3], category: category_objects[0],
    description: 'İstanbul\'da polisiye', 
    publication_year: 2003, stock_count: 4 },
  { title: 'Aşk', author: authors[4], category: category_objects[0],
    description: 'Şems ve Rumi\'nin hikayesi', 
    publication_year: 2009, stock_count: 6 },
  
  # Bilim Kurgu
  { title: 'Vakıf', author: authors[5], category: category_objects[1],
    description: 'Galaktik imparatorluk serisi', 
    publication_year: 1951, stock_count: 3 },
  { title: 'Ben, Robot', author: authors[5], category: category_objects[1],
    description: 'Robot hikayeleri', 
    publication_year: 1950, stock_count: 4 },
  
  # Bilim
  { title: 'Cosmos', author: authors[6], category: category_objects[5],
    description: 'Evren ve bilim', 
    publication_year: 1980, stock_count: 2 },
  
  # Tarih
  { title: 'Sapiens', author: authors[7], category: category_objects[2],
    description: 'İnsanlığın kısa tarihi', 
    publication_year: 2011, stock_count: 8 },
  { title: 'Homo Deus', author: authors[7], category: category_objects[2],
    description: 'Yarının kısa bir tarihi', 
    publication_year: 2015, stock_count: 5 }
]

books = books_data.map do |data|
  Book.create!(data)
end

puts "Created #{Book.count} books"

puts "Creating loans..."

# Aktif ödünç almalar
Loan.create!(
  user: member1,
  book: books[0],
  status: :active,
  due_date: 1.week.from_now
)

Loan.create!(
  user: member1,
  book: books[1],
  status: :active,
  due_date: 10.days.from_now
)

Loan.create!(
  user: member2,
  book: books[5],
  status: :active,
  due_date: 3.days.from_now
)

# Gecikmiş ödünç
overdue_loan = Loan.create!(
  user: member2,
  book: books[6],
  status: :active,
  due_date: 5.days.ago
)
overdue_loan.update_column(:status, :overdue)

# Tamamlanmış ödünç almalar
Loan.create!(
  user: member1,
  book: books[8],
  status: :completed,
  return_date: 2.days.ago,
  due_date: 1.week.ago
)

puts "Created #{Loan.count} loans"

puts "Creating reviews..."

Review.create!(
  user: member1,
  book: books[0],
  rating: 5,
  content: 'Orhan Pamuk\'un en iyi eserlerinden biri. Mutlaka okunmalı.'
)

Review.create!(
  user: member2,
  book: books[0],
  rating: 4,
  content: 'Çok etkileyici bir roman. Kars\'ı çok iyi anlatmış.'
)

Review.create!(
  user: member1,
  book: books[1],
  rating: 5,
  content: 'Türk edebiyatının başyapıtlarından. Çok duygusal bir hikaye.'
)

Review.create!(
  user: member2,
  book: books[8],
  rating: 5,
  content: 'İnsanlık tarihini çok güzel anlatıyor. Herkese tavsiye ederim.'
)

Review.create!(
  user: member1,
  book: books[9],
  rating: 4,
  content: 'Sapiens\'in devamı olarak çok başarılı. Geleceği merak edenlere önerilir.'
)

puts "Created #{Review.count} reviews"

puts "\n" + "="*50
puts "Seed data created successfully!"
puts "="*50
puts "Users: #{User.count} (Admin: 1, Librarian: 1, Members: 3)"
puts "Categories: #{Category.count}"
puts "Authors: #{Author.count}"
puts "Books: #{Book.count}"
puts "Loans: #{Loan.count} (Active: #{Loan.active.count}, Overdue: #{Loan.overdue.count})"
puts "Reviews: #{Review.count}"
puts "\nLogin credentials:"
puts "Admin: admin@library.com / 123456"
puts "Librarian: librarian@library.com / 123456"
puts "Member 1: member1@example.com / 123456"
puts "Member 2: member2@example.com / 123456"
puts "Member 3 (Cezalı): member3@example.com / 123456"
puts "="*50