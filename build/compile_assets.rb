# frozen_string_literal: true

require "fileutils"
require "sass-embedded"
require "open3"

def public_target(default)
  unless ENV["ASSETS_VERSION"]
    return default
  end

  default.gsub "/public", "/public/static/#{ENV['ASSETS_VERSION']}"
end

def build_sass(source, destination)
  result = Sass.compile(
    source,
    style: :compressed,
    source_map: true,
    source_map_include_sources: true,
    silence_deprecations: %w[import],
    load_paths: ["./node_modules", "."],
  )
  css = result.css
  css += "\n/*# sourceMappingURL=#{File.basename(destination)}.map */\n"
  File.write(destination, css)
  File.write("#{destination}.map", result.source_map)
end

def build_js(source)
  output_directory = public_target("./public/javascript")
  output = File.basename(source)

  if source.match?(/min\.[mc]?js$/)
    FileUtils.copy(source, output_directory)
  else
    _, stderr, status = Open3.capture3(
      "node_modules/.bin/terser",
      source,
      "--source-map", "url=#{output}.map,includeSources=true",
      "-o", File.join(output_directory, output)
    )
    raise stderr unless status.success?
  end
end

assets_version_file = File.join(__dir__, "../ASSETS_VERSION")
if ENV["ASSETS_VERSION"].nil? && File.exist?(assets_version_file)
  ENV["ASSETS_VERSION"] = File.read(assets_version_file).chomp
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
Dir.glob("./assets/javascript/*.{js,mjs}").each { build_js(it) }

puts "Copying robots.txt"
FileUtils.copy_entry "./assets/robots.txt", "./public/robots.txt"
