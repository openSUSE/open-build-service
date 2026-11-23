class RequestDecisionDropdownComponentPreview < ViewComponent::Preview
  # Preview at http://HOST:PORT/rails/view_components/request_decision_dropdown_component
  # The dropdown is only rendered if the logged-in user is allowed to handle the request
  def default
    bs_request = BsRequest.where(state: %i[new review]).last
    render(RequestDecisionDropdownComponent.new(bs_request: bs_request))
  end
end
