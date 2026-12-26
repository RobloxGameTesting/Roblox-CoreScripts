local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Avatar = require(Foundation.Components.Avatar)
local AvatarSize = require(Foundation.Enums.AvatarSize)
local ControlState = require(Foundation.Enums.ControlState)
local Types = require(Foundation.Components.Types)
local UserPresence = require(Foundation.Enums.UserPresence)
local View = require(Foundation.Components.View)
local getStateLayerStyle = require(Foundation.Components.Interactable.getStateLayerStyle)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function TilePlayerAvatar(props)
	local tokens = useTokens()
	local size_2400 = tokens.Size.Size_2400

	local state, setState = React.useBinding(0)
	local state2, setState2 = React.useBinding(1)
	local result = React.useMemo(function()
		return React.joinBindings({ state, state2 }):map(function(list)
			return list[1] / list[2]
		end)
	end, {})
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end, {})
	local onAbsoluteSizeChanged2 = React.useCallback(function(guiObject)
		if guiObject.AbsoluteSize.X > 0 then
			setState2(guiObject.AbsoluteSize.X / 100)
		end
	end, {})

	local offset
	if props.userPresence == UserPresence.InExperience then
		offset = tokens.Stroke.Thicker + tokens.Stroke.Standard
	else
		offset = 0
	end

	local sum = size_2400 + offset * 2

	return React.createElement(View, {
		Size = UDim2.fromScale(1, 1),
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, {
		Reference = React.createElement(View, {
			Size = UDim2.fromOffset(100, 0),
			onAbsoluteSizeChanged = onAbsoluteSizeChanged2,
		}),
		AvatarContainer = React.createElement(View, {
			Size = UDim2.fromOffset(sum, sum),
			padding = UDim.new(0, offset),
		}, {
			Scale = React.createElement("UIScale", {
				Scale = result:map(function(value: number)
					return value / sum
				end),
			}),
			Avatar = React.createElement(Avatar, {
				userId = props.userId,
				userPresence = props.userPresence,
				includeProfileFrame = props.includeProfileFrame,
				size = AvatarSize.Pictogram,
				backgroundStyle = props.backgroundStyle or tokens.Color.Shift.Shift_200,
				testId = `{props.testId}--avatar`,
			}),
		}),

		StateLayer = if props.controlState
			then React.createElement(View, {
				tag = "size-full-full radius-circle",
				backgroundStyle = props.controlState:map(function(value)
					return getStateLayerStyle(tokens, nil, value)
				end),
				ZIndex = 2,
				testId = `{props.testId}--state-layer`,
			})
			else nil,
	})
end

return React.memo(TilePlayerAvatar)