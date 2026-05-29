require 'csv'
require 'date'

input_file  = ARGV[0] || 'periode.csv'
output_file = ARGV[1] || input_file.sub(/\.csv$/, '_gsheet.csv')

TYPE_PAR_SOUS_CATEGORIE = {
  'Internet et telephonie'        => 'Fixe obligatoire',
  'Banque et assurance - autre'   => 'Fixe obligatoire',
  'Frais bancaires'               => 'Fixe obligatoire',
  'Consultation medicale'         => 'Variable obligatoire',
  'Pharmacie'                     => 'Variable obligatoire',
  'Transports en commun'          => 'Variable obligatoire',
  'Carburant'                     => 'Variable obligatoire',
  'Restaurant'                    => 'Non obligatoire',
  'Video, Musique et jeux'        => 'Non obligatoire',
  'Livres, Magazines'             => 'Non obligatoire',
  'High-Tech/Electromenager'      => 'Non obligatoire',
  'Coiffeurs et soins du corps'   => 'Non obligatoire',
}.freeze

TYPE_PAR_CATEGORIE = {
  'Logement - maison'    => 'Fixe obligatoire',
  'Banque et assurances' => 'Fixe obligatoire',
  'Sante'                => 'Variable obligatoire',
  'Transports'           => 'Variable obligatoire',
  'Alimentation'         => 'Variable obligatoire',
  'Loisirs et vacances'  => 'Non obligatoire',
  'Shopping et services' => 'Non obligatoire',
}.freeze

MOIS_FR = %w[janvier février mars avril mai juin juillet août septembre octobre novembre décembre].freeze

def mois_fr(date)
  MOIS_FR[date.month - 1]
end

def classify(categorie, sous_categorie)
  TYPE_PAR_SOUS_CATEGORIE[sous_categorie] ||
    TYPE_PAR_CATEGORIE[categorie] ||
    ''
end

def parse_amount(str)
  return 0.0 if str.nil? || str.strip.empty?
  str.strip.gsub(',', '.').to_f
end

def format_amount(value)
  format('%.2f', value).gsub('.', ',')
end

rows = []

CSV.foreach(input_file, col_sep: ';', headers: true, encoding: 'UTF-8') do |row|
  debit  = parse_amount(row['Debit'])
  credit = parse_amount(row['Credit'])
  montant = (debit + credit).round(2)

  date_str = row['Date operation']&.strip
  date_obj = Date.strptime(date_str, '%d/%m/%Y')

  rows << [
    date_str,
    row['Libelle simplifie']&.strip,
    format_amount(montant),
    '',
    '',
    mois_fr(date_obj),
    date_obj
  ]
end

sorted = rows.sort_by { |r| r[6] }

HEADER = ['Date', 'Libelle', 'Montant', 'Categories', 'Type', 'Mois'].freeze

CSV.open(output_file, 'w', col_sep: ';', encoding: 'UTF-8') do |csv|
  csv << HEADER
  sorted.each { |r| csv << r[0..5] }
end

puts "Fichier prêt pour Google Sheets : #{output_file}"
