class Contact
  attr_reader :id, :first_name, :last_name, :email, :phone

  def initialize(id, first_name, last_name, email, phone)
    @id = id
    @first_name = first_name
    @last_name = last_name
    @email = email
    @phone = phone
  end

  def display
    puts "======================"
    puts "Contact ##{@id}"
    puts "Nom: #{@first_name} #{@last_name}"
    puts "Email: #{@email}"
    puts "Téléphone: #{@phone}"
    puts "======================"
  end

  def to_csv
    [@id, @first_name, @last_name, @email, @phone].join(",")
  end

  def self.from_csv(line)
    values = line.split(",")
    id = values[0].to_i
    first_name = values[1]
    last_name = values[2]
    email = values[3]
    phone = values[4]
    self.new(id, first_name, last_name, email, phone)
  end
end

class ContactManager
  DEFAULT_FILE = "contacts.csv"

  attr_reader :contacts

  def initialize
    @contacts = []
    @next_id = 1
  end

  def load_contacts
    return unless File.exist?(DEFAULT_FILE)

    File.readlines(DEFAULT_FILE).each do |line|
      @contacts << Contact.from_csv(line)
    end

    @next_id = @contacts.map(&:id).max + 1
  end

  def save_contacts
    File.open(DEFAULT_FILE, "w+") do |file|
      @contacts.each do |contact|
        file.puts contact.to_csv
      end
    end
  end

  def create_contact(first_name, last_name, email, phone)
    @contacts << Contact.new(@next_id, first_name, last_name, email, phone)
    save_contacts
    @next_id += 1
  end

  def delete_contact(id)
    @contacts.delete_if { |contact| contact.id == id }
    save_contacts
  end

  def search_contacts(query)
    @contacts.select do |contact|
      name = "#{contact.first_name} #{contact.last_name}"
      contact.id == query.to_i || name.downcase.match?(query.downcase)
    end
  end
end

def ask_user(prompt)
  print prompt
  gets.chomp
end

def display_help
  puts "- list: affiche la liste des contacts"
  puts "- add: crée un nouveau contact"
  puts "- del: supprime un contact"
  puts "- find: cherche un contact par son ID ou son nom"
  puts "- exit: quitte le programme"
end

def launch_program
  manager = ContactManager.new
  manager.load_contacts

  display_help

  loop do
    command = ask_user("-> ")

    case command
    when "exit" then break
    when "help" then display_help
    when "list" then manager.contacts.each(&:display)
    when "add"
      first_name = ask_user("Prénom : ")
      last_name = ask_user("Nom : ")
      email = ask_user("Email : ")
      phone = ask_user("Téléphone : ")
      manager.create_contact(first_name, last_name, email, phone)
    when "del"
      id = ask_user("ID : ")
      manager.delete_contact(id.to_i)
    when "find"
      query = ask_user("ID ou nom : ")
      contacts = manager.search_contacts(query)
      contacts.any? ? contacts.each(&:display) : puts("Aucun contact correspondant")
    else
      puts "Commande inconnue"
    end
  end

  puts "Au revoir !"
end

if __FILE__ == $0
  launch_program
end
