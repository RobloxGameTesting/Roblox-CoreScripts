local Chrome = script:FindFirstAncestor("Chrome")
local CorePackages = game:GetService("CorePackages")

local Constants = require(Chrome.ChromeShared.Unibar.Constants)
local Flags = require(Chrome.ChromeShared.Flags)
local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local useMappedSignal = require(CorePackages.Workspace.Packages.Chrome).Hooks.useMappedSignal
local usePartyIcon = require(Chrome.Integrations.Party.usePartyIcon)

local MappedSignal = ChromeUtils.MappedSignal
local useTokens = Foundation.Hooks.useTokens
local UnibarStyle = require(CorePackages.Workspace.Packages.Chrome).UnibarStyle

local SubMenuContext = require(Chrome.ChromeShared.Unibar.SubMenuContext)
local InExperienceAppChatModal = require(CorePackages.Workspace.Packages.AppChat.InExperienceAppChatModal)

local FFlagTokenizeUnibarConstantsWithStyleProvider = Flags.FFlagTokenizeUnibarConstantsWithStyleProvider

local function PartyIcon()
	local tokens = useTokens()

	local ICON_SIZE
	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		ICON_SIZE = UnibarStyle.use().ICON_SIZE
	else
		ICON_SIZE = Constants.ICON_SIZE
	end

	local mappedSignal = MappedSignal.new(InExperienceAppChatModal.default.visibilitySignal.Event, function(_)
		return InExperienceAppChatModal:getVisible()
	end)

	local mappedSignal2 = useMappedSignal(mappedSignal)
	local partyIcon = usePartyIcon(
		ICON_SIZE,
		24,
		mappedSignal2 and "icons/menu/2-person-with-bubble-on" or "icons/menu/2-person-with-bubble"
	)

	local subMenu = React.useContext(SubMenuContext)
	local function getTransparency(transparency: number) -- 4 equivalent calls inferred from this helper
		if subMenu then
			return (subMenu:map(function(value)
				return transparency + (1 - transparency) * (1 - value)
			end))
		end
		return transparency
	end

	return React.createElement(Foundation.View, {
		Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE),
	}, {
		Icon = React.createElement(Foundation.Image, {
			Size = partyIcon.size:map(function(value)
				return UDim2.fromOffset(value, value)
			end),
			backgroundStyle = if partyIcon.image.backgroundColor
				then {
					Color3 = partyIcon.image.backgroundColor,
					Transparency = getTransparency(0), -- inferred equivalent call
				}
				else tokens.Color.None,
			Image = partyIcon.image.thumbnail,
			imageStyle = {
				Color3 = tokens.Color.Content.Emphasis.Color3,
				Transparency = getTransparency(tokens.Color.Content.Emphasis.Transparency), -- inferred equivalent call
			},
			tag = "anchor-center-center position-center-center radius-circle",
		}),
		Badge = React.createElement(Foundation.View, {
			Position = UDim2.new(1, -tokens.Stroke.Thicker, 0, tokens.Stroke.Thicker),
			backgroundStyle = {
				Color3 = tokens.Color.System.Success.Color3,
				Transparency = getTransparency(tokens.Color.System.Success.Transparency), -- inferred equivalent call
			},
			stroke = {
				Color = tokens.Color.Surface.Surface_0.Color3,
				Transparency = getTransparency(tokens.Color.Surface.Surface_0.Transparency), -- inferred equivalent call
				Thickness = tokens.Stroke.Thicker,
			},
			tag = "anchor-top-right radius-circle size-200 stroke-thicker",
			ZIndex = 2,
		}),
	})
end

return PartyIcon