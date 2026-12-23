module Helper
  # Add content security directives to allow Google Analytics
  # See https://developers.google.com/tag-platform/tag-manager/web/csp
  module GoogleCsp
    DIRECTIVES = {
      # preview_mode: {
      #   script_src: "https://tagmanager.google.com https://tagmanager.google.com",
      #   style_src: "https://tagmanager.google.com https://tagmanager.google.com https://fonts.googleapis.com",
      #   img_src: "https://www.googletagmanager.com https://ssl.gstatic.com https://www.gstatic.com",
      #   font_src: "https://fonts.gstatic.com data:",
      # },
      google_analytics_4: {
        script_src: "https://www.googletagmanager.com",
        connect_src: "https://www.googletagmanager.com https://*.google-analytics.com",
      },
    }.freeze

    def self.add_options_for_google_analytics(base_options)
      return base_options unless ENV["GTM_PROPERTY_FINDING"] || ENV["GTM_PROPERTY_GETTING"]

      DIRECTIVES.each_value do |directive_group|
        directive_group.each do |directive, policy|
          base_options[directive] = if base_options[directive]
                                      [base_options[directive], policy].join(" ")
                                    else
                                      "'self' #{policy}" # always ensure 'self' is included first as this is inherited from the default-src directive
                                    end
        end
      end

      base_options
    end
  end
end
