module ApplicationHelper
  PROJECT_COLOR_PALETTE = %w[
    #2563eb
    #7c3aed
    #db2777
    #ea580c
    #0891b2
    #16a34a
    #ca8a04
    #dc2626
    #4338ca
    #0f766e
  ].freeze

  def nav_link_to(label, path, icon: nil, active_when: nil)
    active = nav_link_active?(path, active_when)
    css = active ? "nav-link nav-link-active" : "nav-link"
    content_tag :li do
      link_to path, class: css do
        if icon.present?
          safe_join([ui_icon(icon, classes: "h-4 w-4"), content_tag(:span, label)])
        else
          content_tag(:span, label)
        end
      end
    end
  end

  def nav_link_active?(path, active_when = nil)
    return true if current_page?(path)
    return false if active_when.blank?

    case active_when
    when Proc
      active_when.call(self)
    else
      controllers = Array.wrap(active_when).map(&:to_s)
      controllers.include?(controller_name)
    end
  end

  def ui_icon(name, classes: "h-4 w-4")
    path = case name.to_sym
           when :plus then "M12 4.5v15m7.5-7.5h-15"
           when :calendar then "M6.75 3v2.25M17.25 3v2.25M3 18.75V8.25A2.25 2.25 0 0 1 5.25 6h13.5A2.25 2.25 0 0 1 21 8.25v10.5A2.25 2.25 0 0 1 18.75 21H5.25A2.25 2.25 0 0 1 3 18.75ZM3 10.5h18"
           when :clock then "M12 6v6l4.5 2.25M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z"
           when :report then "M3.75 4.5A2.25 2.25 0 0 1 6 2.25h8.69a2.25 2.25 0 0 1 1.59.66l3.06 3.06a2.25 2.25 0 0 1 .66 1.59V19.5A2.25 2.25 0 0 1 17.75 21.75H6A2.25 2.25 0 0 1 3.75 19.5V4.5ZM8.25 9.75h7.5M8.25 13.5h7.5M8.25 17.25h4.5"
           when :search then "m21 21-4.35-4.35M10.5 18a7.5 7.5 0 1 1 0-15 7.5 7.5 0 0 1 0 15Z"
           when :arrow_left then "M10.5 19.5 3 12m0 0 7.5-7.5M3 12h18"
           when :arrow_right then "M13.5 4.5 21 12m0 0-7.5 7.5M21 12H3"
           when :eye then "M2.25 12s3.75-7.5 9.75-7.5 9.75 7.5 9.75 7.5-3.75 7.5-9.75 7.5S2.25 12 2.25 12Zm9.75 3a3 3 0 1 0 0-6 3 3 0 0 0 0 6Z"
           when :pencil then "m16.862 3.487 3.651 3.651M5.25 18.75l3.947-.79a2.25 2.25 0 0 0 1.146-.615l9.623-9.623a1.5 1.5 0 0 0 0-2.121l-1.56-1.56a1.5 1.5 0 0 0-2.121 0l-9.623 9.623a2.25 2.25 0 0 0-.615 1.146l-.79 3.947Z"
           when :trash then "M14.74 9 14.394 18m-4.788 0L9.26 9m9.968-3.21c.342.052.682.107 1.022.166m-1.022-.165L18.16 19.673A2.25 2.25 0 0 1 15.916 21.75H8.084a2.25 2.25 0 0 1-2.244-2.077L4.772 5.79m14.456 0a48.11 48.11 0 0 0-3.478-.397m-12 .562c.34-.059.68-.114 1.022-.165m0 0a48.108 48.108 0 0 1 3.478-.397m7.5 0V4.875A2.25 2.25 0 0 0 13.5 2.625h-3A2.25 2.25 0 0 0 8.25 4.875v.518m7.5 0a48.667 48.667 0 0 0-7.5 0"
           when :home then "M2.25 12 12 3l9.75 9M4.5 9.923V19.5A2.25 2.25 0 0 0 6.75 21.75h10.5A2.25 2.25 0 0 0 19.5 19.5V9.923"
           when :folder then "M2.25 6.75A2.25 2.25 0 0 1 4.5 4.5h4.189a2.25 2.25 0 0 1 1.591.659l1.061 1.06a2.25 2.25 0 0 0 1.591.66H19.5a2.25 2.25 0 0 1 2.25 2.25v8.25a2.25 2.25 0 0 1-2.25 2.25H4.5A2.25 2.25 0 0 1 2.25 17.25V6.75Z"
           when :ticket then "M16.5 5.25v13.5m-9-13.5v13.5m-2.25-9.75h13.5M5.25 15h13.5M4.5 3.75h15a1.5 1.5 0 0 1 1.5 1.5v13.5a1.5 1.5 0 0 1-1.5 1.5h-15A1.5 1.5 0 0 1 3 18.75V5.25a1.5 1.5 0 0 1 1.5-1.5Z"
           when :chart then "M3 3v18h18M7.5 15v-3m4.5 3V8.25M16.5 15v-6"
           when :settings then "M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 0 0 2.573 1.066c1.544-.94 3.31.826 2.37 2.37a1.724 1.724 0 0 0 1.066 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 0 0-1.066 2.573c.94 1.544-.826 3.31-2.37 2.37a1.724 1.724 0 0 0-2.573 1.066c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 0 0-2.572-1.066c-1.544.94-3.31-.826-2.37-2.37a1.724 1.724 0 0 0-1.066-2.573c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 0 0 1.066-2.572c-.94-1.544.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.066ZM15 12a3 3 0 1 1-6 0 3 3 0 0 1 6 0Z"
           when :moon then "M21.752 15.002A9.718 9.718 0 0 1 12 21.75c-5.385 0-9.75-4.365-9.75-9.75 0-3.786 2.162-7.067 5.32-8.69a.75.75 0 0 1 1.02.88 7.5 7.5 0 0 0 9.6 9.6.75.75 0 0 1 .88 1.02 9.72 9.72 0 0 1 2.682.192Z"
           when :bars_3 then "M3.75 6.75h16.5M3.75 12h16.5m-16.5 5.25h16.5"
           when :x_mark then "M6 18 18 6M6 6l12 12"
           when :logout then "M15.75 9V5.25A2.25 2.25 0 0 0 13.5 3h-6A2.25 2.25 0 0 0 5.25 5.25v13.5A2.25 2.25 0 0 0 7.5 21h6a2.25 2.25 0 0 0 2.25-2.25V15m-6-3h12m0 0-3-3m3 3-3 3"
           when :check_circle then "M9 12.75 11.25 15 15 9.75M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z"
           when :exclamation_triangle then "m11.25 9.75.041-.02a.75.75 0 0 1 1.418.37l-.307 3.77a.75.75 0 0 1-1.498 0l-.307-3.77a.75.75 0 0 1 .653-.81Zm.75 8.25a.938.938 0 1 0 0-1.875.938.938 0 0 0 0 1.875Zm8.181-4.561L13.06 3.31a1.5 1.5 0 0 0-2.12 0L3.82 13.439a1.5 1.5 0 0 0 1.06 2.561h14.24a1.5 1.5 0 0 0 1.06-2.561Z"
           when :information_circle then "M11.25 10.5h1.5v6h-1.5v-6Zm0-3h1.5V9h-1.5V7.5Zm9.75 4.5a9.75 9.75 0 1 1-19.5 0 9.75 9.75 0 0 1 19.5 0Z"
           else "M12 4.5v15m7.5-7.5h-15"
           end

    tag.svg(viewBox: "0 0 24 24", fill: "none", stroke: "currentColor", "stroke-width": "1.5", "stroke-linecap": "round", "stroke-linejoin": "round", class: classes, aria: { hidden: true }) do
      tag.path(d: path)
    end
  end

  def button_with_icon(label, path, icon:, style: "btn btn-primary", **options)
    link_to path, class: "#{style} gap-2", **options do
      safe_join([ui_icon(icon), content_tag(:span, label)])
    end
  end

  def icon_link(path, icon:, title:, class_name: "icon-btn", **options)
    link_to path, class: class_name, title: title, aria: { label: title }, **options do
      ui_icon(icon)
    end
  end

  def icon_button(path, icon:, title:, method:, confirm: nil, class_name: "icon-btn")
    form_options = { class: "inline-block" }
    form_options[:data] = { turbo_confirm: confirm } if confirm.present?

    button_to path, method: method, class: class_name, title: title, aria: { label: title }, form: form_options do
      ui_icon(icon)
    end
  end

  def back_button(path, label: "Back")
    button_with_icon(label, path, icon: :arrow_left, style: "btn btn-secondary")
  end

  def safe_back_path(fallback: root_path)
    referer = request.referer
    return fallback if referer.blank?

    begin
      uri = URI.parse(referer)
      return fallback if uri.host.present? && uri.host != request.host

      uri.path.presence || fallback
    rescue URI::InvalidURIError
      fallback
    end
  end

  def flash_toast_variant(type)
    key = type.to_s
    return :success if key.in?(%w[notice success])
    return :error if key.in?(%w[alert error])

    :info
  end

  def flash_toast_title(type)
    case flash_toast_variant(type)
    when :success then "Success"
    when :error then "Something went wrong"
    else "Notice"
    end
  end

  def flash_toast_icon(type)
    case flash_toast_variant(type)
    when :success then :check_circle
    when :error then :exclamation_triangle
    else :information_circle
    end
  end

  def flash_toast_entries(flash_hash)
    flash_hash.each_with_object([]) do |(type, message), entries|
      next if message.blank?

      Array.wrap(message).flatten.compact.each do |item|
        next if item.blank?

        entries << { type:, message: item.to_s }
      end
    end
  end

  def flash_toast_lines(message)
    lines = message.to_s.split(/\r?\n/).map(&:strip).reject(&:blank?)
    lines.presence || [message.to_s]
  end

  def project_calendar_color(project_id)
    PROJECT_COLOR_PALETTE[project_id.to_i % PROJECT_COLOR_PALETTE.length]
  end
end
