# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/atv"

describe ATV do
  def assert_value(expected, actual)
    expected.nil? ? _(actual).must_be_nil : _(actual).must_equal(expected)
  end

  describe 'with separators' do
    describe '#each' do
      it 'with a block it yields rows of data as CSV rows and ignores commented lines' do
        data_as_table = <<-TEXT
|-----------+--------------------+--------------|
| name      | dob                | predictable? |
|-----------+--------------------+--------------|
| Malcolm   | September 20, 2468 | false        |
| Reynolds  |                    |              |
|-----------+--------------------+--------------|
| Zoe       | February 15, 2484  |              |
| Washburne |                    |              |
|-----------+--------------------+--------------|
| Jane      |                    | true         |
|-----------+--------------------+--------------|
# | Inara     | October 14, 2489   |              |
# | Sara      |                    |              |
# |-----------+--------------------+--------------|
| Derrial   | null               | true         |
| Book      |                    |              |
|-----------+--------------------+--------------|
        TEXT

        expected = [
          ['Malcolm Reynolds', 'September 20, 2468', false],
          ['Zoe Washburne', 'February 15, 2484', nil],
          ['Jane', nil, true],
          ['Derrial Book', nil, true]
        ]

        i = 0

        ATV.new(StringIO.new(data_as_table)).each do |row|
          _(row.fields).must_equal(expected[i])
          assert_value(expected[i][0], row[0])
          assert_value(expected[i][0], row["name"])
          assert_value(expected[i][1], row[1])
          assert_value(expected[i][1], row["dob"])
          assert_value(expected[i][2], row[2])
          assert_value(expected[i][2], row["predictable?"])
          i += 1
        end
        _(i).must_equal(4)
      end

      it 'without a block it returns an enumerator of data as CSV rows' do
        data_as_table = <<-TEXT
|-----------+--------------------+--------------|
| name      | dob                | predictable? |
|-----------+--------------------+--------------|
| Malcolm   | September 20, 2468 | false        |
| Reynolds  |                    |              |
|-----------+--------------------+--------------|
| Zoe       | February 15, 2484  |              |
| Washburne |                    |              |
|-----------+--------------------+--------------|
        TEXT

        expected = [
          ['Malcolm Reynolds', 'September 20, 2468', false],
          ['Zoe Washburne', 'February 15, 2484', nil],
        ]

        atv = ATV.new(StringIO.new(data_as_table))

        _(atv.each).must_be_instance_of(Enumerator)
        _(atv.each.map(&:fields)).must_equal(expected)
      end
    end

    describe "#headers" do
      it 'returns all the headers' do
        data_as_table = <<-TEXT
|-----------+--------------------+--------------|
| name      | dob                | predictable? |
|-----------+--------------------+--------------|
| Malcolm   | September 20, 2468 | false        |
| Reynolds  |                    |              |
|-----------+--------------------+--------------|
| Zoe       | February 15, 2484  |              |
| Washburne |                    |              |
|-----------+--------------------+--------------|
        TEXT
        _(ATV.new(StringIO.new(data_as_table)).headers).must_equal(%w[name dob predictable?])
      end
    end

    describe ".from_string(string)" do
      it "reads rows from a string" do
        table = <<~TEXT
          |------|
          | name |
          |------|
          | Zoe  |
          |------|
        TEXT

        _(ATV.from_string(table).map(&:fields)).must_equal([["Zoe"]])
      end
    end
  end

  describe 'with separators, indented' do
    describe '#each' do
      it 'with a block it yields rows of data as CSV rows' do
        data_as_table = <<TEXT
          |-----------+--------------------+--------------|
          | name      | dob                | predictable? |
          |-----------+--------------------+--------------|
          | Malcolm   | September 20, 2468 | false        |
          | Reynolds  |                    |              |
          |-----------+--------------------+--------------|
          | Zoe       | February 15, 2484  |              |
          | Washburne |                    |              |
          |-----------+--------------------+--------------|
TEXT

        expected = [
          ['Malcolm Reynolds', 'September 20, 2468', false],
          ['Zoe Washburne', 'February 15, 2484', nil],
        ]

        atv = ATV.new(StringIO.new(data_as_table))

        i = 0

        atv.each do |row|
          _(row.fields).must_equal(expected[i])
          assert_value(expected[i][0], row[0])
          assert_value(expected[i][0], row["name"])
          assert_value(expected[i][1], row[1])
          assert_value(expected[i][1], row["dob"])
          assert_value(expected[i][2], row[2])
          assert_value(expected[i][2], row["predictable?"])
          i += 1
        end
        _(i).must_equal(2)
      end
    end
  end

  describe 'without separators' do
    describe '#each' do
      it 'with a block it yields rows of data as CSV rows' do
        data_as_table = <<-TEXT
|-----------+--------------------+--------------|
| name      | dob                | predictable? |
|-----------+--------------------+--------------|
| Malcolm   | September 20, 2468 | false        |
| Zoe       | February 15, 2484  |              |
| Derrial   | null               | true         |
|-----------+--------------------+--------------|
        TEXT

        expected = [
          ["Malcolm", "September 20, 2468", false],
          ["Zoe", "February 15, 2484", nil],
          ["Derrial", nil, true]
        ]

        atv = ATV.new(StringIO.new(data_as_table))

        i = 0

        atv.each do |row|
          _(row.fields).must_equal(expected[i])
          assert_value(expected[i][0], row[0])
          assert_value(expected[i][0], row["name"])
          assert_value(expected[i][1], row[1])
          assert_value(expected[i][1], row["dob"])
          assert_value(expected[i][2], row[2])
          assert_value(expected[i][2], row["predictable?"])
          i += 1
        end
        _(i).must_equal(3)
      end
    end
  end

  describe 'without separators, indented' do
    describe '#each' do
      it 'with a block it yields rows of data as CSV rows' do
        data_as_table = <<TEXT
          |-----------+--------------------+--------------|
          | name      | dob                | predictable? |
          |-----------+--------------------+--------------|
          | Malcolm   | September 20, 2468 | false        |
          | Zoe       | February 15, 2484  |              |
          | Derrial   | null               | true         |
          |-----------+--------------------+--------------|
TEXT

        expected = [
          ["Malcolm", "September 20, 2468", false],
          ["Zoe", "February 15, 2484", nil],
          ["Derrial", nil, true]
        ]
        atv = ATV.new(StringIO.new(data_as_table))

        i = 0

        atv.each do |row|
          _(row.fields).must_equal(expected[i])
          assert_value(expected[i][0], row[0])
          assert_value(expected[i][0], row["name"])
          assert_value(expected[i][1], row[1])
          assert_value(expected[i][1], row["dob"])
          assert_value(expected[i][2], row[2])
          assert_value(expected[i][2], row["predictable?"])
          i += 1
        end
        _(i).must_equal(3)
      end
    end
  end
end
