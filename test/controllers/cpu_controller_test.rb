require "test_helper"

class CpuControllerTest < ActionDispatch::IntegrationTest
  test "index responds with no content" do
    get cpu_index_url, params: { ms: 1 }
    assert_response :no_content
  end

  test "index busy-waits for at least the requested duration" do
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    get cpu_index_url, params: { ms: 50 }
    elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - started

    assert_response :no_content
    assert_operator elapsed, :>=, 0.05
  end

  test "index without ms returns immediately" do
    get cpu_index_url
    assert_response :no_content
  end
end
