# frozen_string_literal: true

require File.expand_path('../test_helper', __dir__)

class DownloadControllerTest < ActionDispatch::IntegrationTest
  test 'download package returns a valid json document' do
    VCR.use_cassette('download package returns a valid json document') do
      get '/download/package.json?project=openSUSE%3ATools&package=osc'
      assert_response :success
      # Check if the schema is right
      json_item = JSON.parse(response.body).values.first
      repo_link = 'https://download.opensuse.org/repositories'
      assert_match %r{#{repo_link}/openSUSE:Tools/(.*)/}, json_item['repo']
      # The key is filename, the value is link to that file on the server
      package_name = json_item['package'].keys.first
      package_link = json_item['package'].values.first
      assert_match(/osc(.*)/, package_name)
      assert_match %r{#{repo_link}/openSUSE:/Tools/(.*)/#{package_name}}, package_link
    end
  end

  test 'appliance links point to the directory the image is published in' do
    stub_appliance_requests

    get '/download/appliance?project=OBS:Server:2.10'
    assert_response :success

    images_url = 'https://download.opensuse.org/repositories/OBS:Server:2.10/images'
    assert_select "a[href='#{images_url}/obs-server.x86_64.qcow2']", 1
    assert_select "a[href='#{images_url}/iso/obs-server.x86_64.install.iso']", 1
  end

  private

  def stub_appliance_requests
    stub_request(:get, %r{/public/distributions}).to_return(body: '<distributions/>')
    stub_request(:get, %r{/api/v0/distributions\.json}).to_return(body: '{"Leap": []}')
    stub_request(:get, %r{/published/OBS:Server:2\.10/images})
      .to_return(body: '<directory><entry name="iso"/><entry name="obs-server.x86_64.qcow2"/></directory>')
    # The most recently declared stub wins, so this has to come last
    stub_request(:get, %r{/published/OBS:Server:2\.10/images/iso})
      .to_return(body: '<directory><entry name="obs-server.x86_64.install.iso"/></directory>')
  end
end
