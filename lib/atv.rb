# frozen_string_literal: true

require "csv"
require "stringio"

require_relative "atv/version"

class ATV
  include Enumerable

  SUBSTITUTIONS = {
    "true" => true,
    "false" => false,
    "null" => nil,
    "" => nil
  }.freeze

  SEPARATOR_LINE_RE = /^\s*\|\-/.freeze
  COMMENT_LINE_RE = /^\s*#/.freeze

  attr_reader :headers

  def initialize(io)
    @io = io
    @has_separators = has_separators?(@io)
    @io.rewind
    @io.readline
    @headers = split_table_line(@io.readline.chomp)
    @io.readline
  end

  def each
    return enum_for(__method__) unless block_given?

    line_data = []
    @io.each_line do |line|
      next if line.match?(COMMENT_LINE_RE)
      if (!@has_separators && !line_data.empty?) || line.match?(SEPARATOR_LINE_RE)
        folded_items = line_data.transpose.map { |tokens| tokens.join(" ").rstrip }
        converted_folded_items = folded_items.map { |token| SUBSTITUTIONS.fetch(token, token) }
        csv_row = CSV::Row.new(@headers, converted_folded_items)
        yield csv_row if csv_row.size > 0
        line_data = []
        next if @has_separators
      end
      line_data << split_table_line(line)
    end
  end

  def self.from_string(string)
    new(StringIO.new(string))
  end

  protected

  def split_table_line(line)
    line.strip!
    return [] if line.empty?
    line[1..].split("|").map(&:strip)
  end

  def has_separators?(io)
    3.times { io.readline }

    separator_count = 0
    io.each_line do |line|
      next unless line.match?(SEPARATOR_LINE_RE)

      separator_count += 1
      return true if separator_count > 1
    end

    false
  end
end
