# frozen_string_literal: true

require_relative 'krabkytta'

abort 'Please pass a file to check.' if ARGV.empty?

path = ARGV[0]

def print_problems(file, problems)
  problems.each do |problem|
    summary, *details = problem.lines(chomp: true)
    indent = summary[/\A[ \t]*/]
    summary = summary.lstrip
    line = summary[/\A(?:Line|On line|At around line) (\d+)\b/, 1]
    location = [file, line].compact.join(':')

    puts "#{location}: #{summary}"
    details.each do |detail|
      puts detail.empty? ? '' : "  #{detail.delete_prefix(indent)}"
    end
  end
end

def process(path)
  if File.directory? path
    files = Dir.glob("#{path}/**/*.ks")

    abort 'No files found in the directory.' if files.empty?

    files.each do |file|
      problems = KrabKytta.check file
      next if problems.empty?

      print_problems(file, problems)
      puts
    end
  else
    problems = KrabKytta.check path
    puts "#{path}:" if problems.empty?
    print_problems(path, problems)
  end
rescue StandardError
  abort 'An error occurred — please ensure your krabkytta.yaml file is in order.'
end



process path
