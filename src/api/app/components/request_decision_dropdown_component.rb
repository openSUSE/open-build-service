class RequestDecisionDropdownComponent < ApplicationComponent
  attr_reader :bs_request, :package_maintainers, :show_project_maintainer_hint, :css_class

  def initialize(bs_request:, package_maintainers: nil, show_project_maintainer_hint: false, css_class: nil)
    super()

    @bs_request = bs_request
    @package_maintainers = package_maintainers
    @show_project_maintainer_hint = show_project_maintainer_hint
    @css_class = css_class
  end

  def render?
    policy(bs_request).handle_request?
  end
end
