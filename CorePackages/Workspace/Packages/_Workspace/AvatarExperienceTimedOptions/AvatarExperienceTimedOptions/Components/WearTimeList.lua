local AvatarExperienceTimedOptions = script:FindFirstAncestor("AvatarExperienceTimedOptions")
local parent = AvatarExperienceTimedOptions.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local WearTimeListItem = require(script.Parent.WearTimeListItem)

local function WearTimeList(props)
	local children = {}

	for layoutOrder, option in props.options do
		children["WearTimeListItem_" .. tostring(layoutOrder)] = React.createElement(WearTimeListItem, {
			days = option.days,
			price = option.price,
			isActive = option.selected ~= nil and option.selected,
			onActivated = if props.onOptionActivated
				then function()
					props.onOptionActivated(layoutOrder)
				end
				else nil,

			LayoutOrder = layoutOrder,
		})
	end

	return React.createElement(View, {
		tag = "col gap-small size-full-0 auto-y padding-small radius-medium stroke-default stroke-thick",
		LayoutOrder = props.LayoutOrder,
	}, children)
end

return WearTimeList