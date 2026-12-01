# frozen_string_literal: true

require_relative 'krabkytta'

abort 'Please pass a file to check.' if ARGV.empty?

path = ARGV[0]

def process(path)
  if File.directory? path
    files = Dir.glob("#{path}/**/*.ks")

    abort 'No files found in the directory.' if files.empty?

    files.each do |file|
      problems = KrabKytta.check file
      next if problems.empty?

      puts "#{file.capitalize}:"
      problems.each { |problem| puts "#{problem}\n" }
      puts "\n"
    end
  else
    problems = KrabKytta.check path
    puts "#{path.capitalize}:"
    problems.each { |problem| puts "#{problem}\n" }
  end
rescue StandardError
  abort 'An error occurred — please ensure your krabkytta.yaml file is in order.'
end



process path
