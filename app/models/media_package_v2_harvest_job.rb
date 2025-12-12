require 'aws-sdk-mediapackagev2'

class MediaPackageV2HarvestJob < ApplicationRecord
  include MediaPackageV2Helper
  include EnvHelper

  belongs_to :conference
  belongs_to :media_package_v2_origin_endpoint
  belongs_to :talk

  def job
    return nil unless job_id

    @job ||= media_package_v2_client.get_harvest_job(
      channel_group_name:,
      channel_name:,
      origin_endpoint_name:,
      harvest_job_name: job_id
    )
  end

  def create_harvest_job
    resp = media_package_v2_client.create_harvest_job(create_params)
    update!(job_id: resp.harvest_job_name, status: resp.status)
  end

  def video_url
    "https://#{cloudfront_domain_name}/#{manifest_key}"
  end

  private

  def channel_group_name
    media_package_v2_origin_endpoint.channel.channel_group.name
  end

  def channel_name
    media_package_v2_origin_endpoint.channel.name
  end

  def origin_endpoint_name
    media_package_v2_origin_endpoint.name
  end

  def create_params
    {
      channel_group_name:,
      channel_name:,
      origin_endpoint_name:,
      harvest_job_name: "#{resource_name}_#{id}",
      harvested_manifests: {
        hls_manifests: [
          {
            manifest_name: 'll-hls-index'
          }
        ]
      },
      schedule_configuration: {
        start_time: start_time.iso8601,
        end_time: end_time.iso8601
      },
      destination: {
        s3_destination: {
          bucket_name:,
          destination_path: destination_path
        }
      }
    }
  end

  def destination_path
    "mediapackage/#{conference.abbr}/talks/#{talk_id}/#{id}"
  end

  def manifest_key
    "#{destination_path}/ll-hls-index.m3u8"
  end

  def resource_name
    streaming = media_package_v2_origin_endpoint.streaming
    track = streaming.track
    if review_app?
      "review_app_#{review_app_number}_#{conference.abbr}_track#{track.name}"
    else
      "#{env_name}_#{conference.abbr}_track#{track.name}"
    end
  end

  def bucket_name
    case AWS_LIVE_STREAM_REGION
    when 'us-east-1'
      case env_name
      when 'production'
        'dreamkast-ivs-stream-archive-prd'
      when 'staging'
        'dreamkast-ivs-stream-archive-stg'
      else
        'dreamkast-ivs-stream-archive-dev'
      end
    when 'us-west-2'
      case env_name
      when 'production'
        'dreamkast-archive-prd-us-west-2'
      when 'staging'
        'dreamkast-archive-stg-us-west-2'
      else
        'dreamkast-archive-dev-us-west-2'
      end
    end
  end

  def cloudfront_domain_name
    case AWS_LIVE_STREAM_REGION
    when 'us-east-1'
      case env_name
      when 'production'
        'd3pun3ptcv21q4.cloudfront.net'
      when 'staging'
        'd3i2o0iduabu0p.cloudfront.net'
      else
        'd1jzp6sbtx9by.cloudfront.net'
      end
    when 'us-west-2'
      case env_name
      when 'production'
        'd3pun3ptcv21q4.cloudfront.net'
      when 'staging'
        'd3i2o0iduabu0p.cloudfront.net'
      else
        'd1jzp6sbtx9by.cloudfront.net'
      end
    end
  end
end
