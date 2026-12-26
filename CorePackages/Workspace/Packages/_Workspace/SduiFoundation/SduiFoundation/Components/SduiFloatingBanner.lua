local SduiFoundation = script:FindFirstAncestor("SduiFoundation")
local parent = SduiFoundation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local FloatingBanner = Foundation.FloatingBanner

local function SduiFloatingBanner(props)
	local props2 = {
		isOpen = props.isOpen == nil or props.isOpen,
		title = props.title,
		description = props.description,
		actions = if props.primaryAction
			then {
				primary = { onActivated = props.primaryAction },
			}
			else nil,

		onClose = props.onClose,
		onCloseComplete = props.onCloseComplete,
		testId = props.testId,
	}

	if props.thumbnailComponent then
		props2.thumbnail = {
			type = "Slot",
			children = props.thumbnailComponent,
		}
	elseif props.thumbnailIcon then
		props2.thumbnail = {
			type = "Icon",
			icon = props.thumbnailIcon,
		}
	elseif props.thumbnailImage then
		props2.thumbnail = {
			type = "Image",
			image = props.thumbnailImage,
		}
	elseif props.thumbnailUserId then
		props2.thumbnail = {
			type = "Avatar",
			userId = props.thumbnailUserId,
			userPresence = props.thumbnailUserPresence,
		}
	end

	return React.createElement(FloatingBanner, props2)
end

return React.memo(SduiFloatingBanner)