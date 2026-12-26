local systemScrim = script:FindFirstAncestor("SystemScrim")
local parent = systemScrim.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local function SystemScrim(props)
	local signalState = SignalsReact.useSignalState(props.store.autoDismiss)

	local callback = React.useCallback(function()
		props.store.backgroundScrimActivated:Fire()

		if signalState then
			props.store.setVisibility(false)
		end
	end, { signalState })

	local signalState2 = SignalsReact.useSignalState(props.store.visible)
	local backgroundTransparency = SignalsReact.useSignalBinding(props.store.transparency)

	if not signalState2 then
		return nil
	end

	return (React.createElement("TextButton", {
		Size = UDim2.fromScale(1, 1),
		Visible = true,
		BackgroundTransparency = backgroundTransparency,
		BackgroundColor3 = Color3.new(0, 0, 0),
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		[React.Event.Activated] = callback,
	}))
end

return SystemScrim