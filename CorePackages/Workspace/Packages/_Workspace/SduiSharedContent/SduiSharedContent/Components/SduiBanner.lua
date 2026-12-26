local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SduiCompat = require(parent.SduiCompat)

local Banner = Foundation.Banner

local function getThumbnail(props)
	if props.thumbnailComponent then
		return {
			type = "Slot",
			children = props.thumbnailComponent,
		}
	end
	if props.thumbnailIcon then
		return {
			type = "Icon",
			icon = props.thumbnailIcon,
		}
	end
	if props.thumbnailImage then
		return {
			type = "Image",
			image = props.thumbnailImage,
		}
	end
	if props.thumbnailUserId then
		return {
			type = "Avatar",
			userId = props.thumbnailUserId,
			userPresence = props.thumbnailUserPresence,
		}
	end
	return nil
end

local function withOnClose(p, onClose) -- 2 equivalent calls inferred from this helper
	if onClose then
		p.onClose = onClose
	end
	return p
end

local function SduiBanner(props)
	if props.size == "Small" then
		return React.createElement(
			Banner,
			withOnClose({ -- inferred equivalent call
				size = "Small",
				density = props.density,
				title = props.title,
				description = props.description,
				thumbnail = getThumbnail(props),
				actions = if props.primaryAction
					then {
						primary = { onActivated = props.primaryAction },
					}
					else nil,

				LayoutOrder = props.layoutOrder,
				AnchorPoint = props.anchorPoint,
				Position = props.position,
				Visible = props.visible,
				ZIndex = props.zIndex,
				testId = props.testId,
			}, props.onClose)
		)
	end

	local media = props.media
	if props.media and props.mediaWidth then
		media = {
			image = props.media,
			width = props.mediaWidth,
		}
	end

	local createElement = React.createElement

	local size = props.size
	local density = props.density
	local title = props.title
	local description = props.description

	local actions

	if props.primaryAction or props.secondaryActionText and props.secondaryAction then
		actions = {
			primary = if props.primaryAction then { onActivated = props.primaryAction } else nil,

			secondary = if props.secondaryActionText and props.secondaryAction
				then {
					text = props.secondaryActionText,
					onActivated = props.secondaryAction,
				}
				else nil,
		}
	else
		actions = nil
	end

	local v = {
		size = size,
		density = density,
		title = title,
		description = description,
		media = media,
		actions = actions,
		LayoutOrder = props.layoutOrder,
		AnchorPoint = props.anchorPoint,
		Position = props.position,
		Visible = props.visible,
		ZIndex = props.zIndex,
		testId = props.testId,
	}

	return createElement(Banner, withOnClose(v, props.onClose)) -- inferred equivalent call
end

return React.memo(SduiBanner)