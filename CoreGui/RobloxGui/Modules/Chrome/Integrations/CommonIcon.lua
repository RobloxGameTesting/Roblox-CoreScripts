local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")

local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)

local useStyle = UIBlox.Core.Style.useStyle
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local Constants = require(Chrome.ChromeShared.Unibar.Constants)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local SubMenuContext = require(Chrome.ChromeShared.Unibar.SubMenuContext)
local IconVariant = Foundation.Enums.IconVariant
local IconSize = Foundation.Enums.IconSize
local IconName = Foundation.Enums.IconName

local Flags = require(Chrome.ChromeShared.Flags)
local FFlagTokenizeUnibarConstantsWithStyleProvider = Flags.FFlagTokenizeUnibarConstantsWithStyleProvider
local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local useMappedSignal = Chrome2.Hooks.useMappedSignal
local UnibarStyle = Chrome2.UnibarStyle

local function isFoundationIconName(icon): boolean -- 1 equivalent call inferred from this helper
	return IconName[icon] ~= nil
end

function CommonIconComponent(props)
	local ICON_SIZE
	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		ICON_SIZE = UnibarStyle.use().ICON_SIZE
	else
		ICON_SIZE = Constants.ICON_SIZE
	end

	local mappedSignal = props.activeSignalValue and useMappedSignal(props.activeSignalValue) or false
	local image = props.icon
	if mappedSignal and props.iconOn then
		image = props.iconOn
	end

	local style = useStyle()
	local subMenu = React.useContext(SubMenuContext)
	local color = style.Theme.IconEmphasis.Color
	local transparency = style.Theme.IconEmphasis.Transparency

	if isFoundationIconName(props.icon) then -- inferred equivalent call
		local style2 = if subMenu
			then subMenu:map(function(value)
				return {
					Color3 = color,
					Transparency = transparency + (1 - transparency) * (1 - value),
				}
			end)
			else {
				Color3 = color,
				Transparency = transparency,
			}

		return React.createElement(Foundation.Icon, {
			name = IconName[props.icon],
			size = IconSize.Large,
			style = style2,
			variant = if mappedSignal then IconVariant.Filled else IconVariant.Regular,
		})
	end

	if typeof(image) == "string" and image:sub(1, 11) ~= "rbxasset://" then
		image = Images[image]
	end

	return React.createElement(ImageSetLabel, {
		BackgroundTransparency = 1,
		Image = image,
		Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE),
		ImageColor3 = color,
		ImageTransparency = if subMenu
			then subMenu:map(function(value)
				return transparency + (1 - transparency) * (1 - value)
			end)
			else transparency,
	})
end

function CommonIcon(icon, iconOn, activeSignalValue)
	return React.createElement(CommonIconComponent, {
		icon = icon,
		iconOn = iconOn,
		activeSignalValue = activeSignalValue,
	})
end

return CommonIcon