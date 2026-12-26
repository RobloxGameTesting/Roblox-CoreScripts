local AppPage = require(script.Parent.Parent.RobloxAppEnums).AppPage

return function(p)
	local odpSessionId = p.odpSessionId

	if
		type(odpSessionId) ~= "string"
		or not string.match(odpSessionId, "^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$")
	then
		return nil
	end
	return {
		{
			{
				name = AppPage.AmpV2Wizard,
				extraProps = {
					flow = { name = "OdpCheckpointResume", props = { odpSessionId = odpSessionId } },
					surface = "OdpWebViewHandoff",
				},
			},
		},
	}
end