local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local Foundation = require(parent.Foundation)
local View = Foundation.View

local CardDetails = require(PeopleReactView.Components.Card.CardDetails)
local CardThumbnail = require(PeopleReactView.Components.Card.CardThumbnail)
local CardTooltip = require(PeopleReactView.Components.Card.CardTooltip)

local function PersonCard(props)
	local size = if ReactIs.isBinding(props.width)
		then props.width:map(function(xOffset: number)
			return UDim2.new(0, xOffset, 0, 0)
		end)
		else UDim2.new(0, props.width, 0, 0)

	local state, setState = React.useState(false)

	React.useEffect(function()
		setState(props.showTooltip == true and LocalPlayer ~= nil and props.person.UserId == LocalPlayer.UserId)
	end, { props.showTooltip, props.person })

	local action = React.useCallback(function()
		setState(false)
		props.onDismissTooltip()
	end, {})

	return React.createElement(View, {
		tag = "auto-y",
		Size = size,
		ZIndex = if state then 2 else 1,
		LayoutOrder = props.layoutOrder,
	}, {
		CardContent = React.createElement(
			View,
			{ tag = "size-full-0 auto-y col bg-surface-100 radius-medium" },
			{
				CardThumbnail = React.createElement(CardThumbnail, {
					person = props.person,
					layoutOrder = 1,
					isCompactCardLayout = props.isCompactCardLayout,
				}),
				CardDetails = React.createElement(CardDetails, {
					person = props.person,
					layoutOrder = 2,
					isCompactCardLayout = props.isCompactCardLayout,
				}),
			}
		),
		CardTooltip = if state then React.createElement(CardTooltip, { action = action }) else nil,
	})
end

return React.memo(PersonCard)