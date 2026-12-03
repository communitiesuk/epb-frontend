# frozen_string_literal: true

require "fileutils"
require "sassc-embedded"

def build_sass(source, destination)
  scss = File.read(source)
  css = SassC::Engine.new(scss, style: :compressed, silence_deprecations: %w[import]).render
  File.write(destination, css)
end

assets_version_file = File.join(__dir__, "../ASSETS_VERSION")
if ENV["ASSETS_VERSION"].nil? && File.exist?(assets_version_file)
  ENV["ASSETS_VERSION"] = File.read(assets_version_file).chomp
end

def public_target(default)
  unless ENV["ASSETS_VERSION"]
    return default
  end

  default.gsub "/public", "/public/static/#{ENV['ASSETS_VERSION']}"
end

Dir.glob("./public/*").each { FileUtils.rm_rf(it) }
FileUtils.mkdir_p(public_target("./public")) unless File.directory?(public_target("./public"))

puts "Building Application SASS files"
build_sass "./assets/sass/application.scss", public_target("./public/application.css")

puts "Building Print SASS files"
build_sass "./assets/sass/printable.scss", public_target("./public/printable.css")
build_sass "./assets/sass/print-certificates.scss",
           public_target("./public/print-certificates.css")

puts "Copying GOVUKFrontend fonts"
FileUtils.copy_entry "./node_modules/govuk-frontend/dist/govuk/assets/fonts", public_target("./public/fonts")

puts "Copying images"
FileUtils.copy_entry "./assets/images", public_target("./public/images")

puts "Copying GOVUKFrontend images"
FileUtils.copy_entry "./node_modules/govuk-frontend/dist/govuk/assets/images", public_target("./public/images")

puts "Copying GOVUKFrontend manifest"
FileUtils.copy_entry "./node_modules/govuk-frontend/dist/govuk/assets/manifest.json", public_target("./public/manifest.json")

FileUtils.mkdir(public_target("./public/javascript")) unless File.directory?(public_target("./public/javascript"))

puts "Copying GOVUKFrontend js"
FileUtils.copy(
  [
    "./node_modules/govuk-frontend/dist/govuk/govuk-frontend.min.js",
    "./node_modules/govuk-frontend/dist/govuk/govuk-frontend.min.js.map",
  ],
  public_target("./public/javascript"),
)

puts "Copying javascript"
Dir.glob("./assets/javascript/*.{js,mjs}").each { FileUtils.cp(it, public_target("./public/javascript")) }

puts "Copying robots.txt"
FileUtils.copy_entry "./assets/robots.txt", "./public/robots.txt"
