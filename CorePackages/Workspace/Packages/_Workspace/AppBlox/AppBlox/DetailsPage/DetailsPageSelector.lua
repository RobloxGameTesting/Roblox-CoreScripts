local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local DetailsPageTemplate = require(script.Parent.DetailsPageTemplate)
local DetailsPageTenfootTemplate = require(script.Parent.DetailsPageTenfootTemplate)

local RobloxAppEnums = require(parent.RobloxAppEnums)

local DeviceType = RobloxAppEnums.DeviceType

local React = require(parent.React)

local templates = {
	[DeviceType.Console] = DetailsPageTenfootTemplate,
	[DeviceType.Phone] = DetailsPageTemplate,
	[DeviceType.Desktop] = DetailsPageTemplate,
	[DeviceType.Unknown] = DetailsPageTemplate,
	[DeviceType.Tablet] = DetailsPageTemplate,
	[DeviceType.VR] = DetailsPageTemplate,
}

local function DetailsPageTemplateSelector(props)
	local template = templates[props.deviceType] or DetailsPageTemplate
	return React.createElement(template, props.detailsPageProps)
end

return DetailsPageTemplateSelector