require "test_helper"

class ProjectTest < ActiveSupport::TestCase
  test "period label and title parts" do
    project = Project.new(title: "Mira — AI sales platform", started_on: Date.new(2026, 10, 1))

    assert project.ongoing?
    assert_equal "Oct 2026 – Present", project.period_label
    assert_equal "Mira", project.short_title
    assert_equal "AI sales platform", project.tagline

    project.ended_on = Date.new(2026, 12, 31)
    assert_not project.ongoing?
    assert_equal "Oct 2026 – Dec 2026", project.period_label
  end

  test "period label is nil without a start date" do
    assert_nil Project.new(title: "Plain").period_label
    assert_nil Project.new(title: "Plain").tagline
  end
end
