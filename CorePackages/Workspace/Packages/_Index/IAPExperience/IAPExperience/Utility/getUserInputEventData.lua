return function(
	purchase_flow_uuid: string,
	p: string?,
	p2: string,
	view_name: string,
	input_type: string,
	event_metadata: string?
)
	local purchase_flow = p2
	if p then
		purchase_flow = p .. purchase_flow
	end
	return {
		purchase_flow_uuid = purchase_flow_uuid,
		purchase_flow = purchase_flow,
		view_name = view_name,
		purchase_event_type = "UserInput",
		input_type = input_type,
		event_metadata = event_metadata,
	}
end