local Chrome = script:FindFirstAncestor("Chrome")
local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)
local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)
local Constants = require(Chrome.ChromeShared.Unibar.Constants)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local useMappedSignal = require(CorePackages.Workspace.Packages.Chrome).Hooks.useMappedSignal

local MappedSignal = ChromeUtils.MappedSignal
local useTokens = Foundation.Hooks.useTokens
local UnibarStyle = require(CorePackages.Workspace.Packages.Chrome).UnibarStyle

local SubMenuContext = require(Chrome.ChromeShared.Unibar.SubMenuContext)
local InExperienceAppChatModal = require(CorePackages.Workspace.Packages.AppChat.InExperienceAppChatModal)

local getAppChatNavbarItemConfig = require(CorePackages.Workspace.Packages.AppChat.getAppChatNavbarItemConfig)

local Flags = require(Chrome.ChromeShared.Flags)
local FFlagTokenizeUnibarConstantsWithStyleProvider = Flags.FFlagTokenizeUnibarConstantsWithStyleProvider

local FFlagEnableChatIconUnibarDropdownFixEnabled = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableChatIconUnibarDropdownFixEnabled

local appChatNavbarItemConfig = getAppChatNavbarItemConfig()

local v = {
	integrationId = "",
	shouldShowCustomBadge = true,
	isSquadIndicatorEnabled = false,
}

local function ConnectIcon(p)
	local union = Cryo.Dictionary.union(v, p)
	local tokens = useTokens()

	local ICON_SIZE
	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		ICON_SIZE = UnibarStyle.use().ICON_SIZE
	else
		ICON_SIZE = Constants.ICON_SIZE
	end

	local state, setState = React.useState(InExperienceAppChatModal.default.unreadCount)

	if union.shouldShowCustomBadge then
		React.useEffect(function()
			local eventConnection = InExperienceAppChatModal.default.unreadCountSignal.Event:Connect(function(p)
				setState(p)
			end)
			return function()
				eventConnection:Disconnect()
			end
		end, { setState })
	else
		state = 0
	end

	local state2, setState2, v2
	if union.isSquadIndicatorEnabled then
		state2, setState2 = React.useState(InExperienceAppChatModal.default.currentSquadId)
	end

	React.useEffect(function()
		if union.isSquadIndicatorEnabled then
			local eventConnection = InExperienceAppChatModal.default.currentSquadIdSignal.Event:Connect(
				function(p)
					setState2(p)
				end
			)
			return function()
				eventConnection:Disconnect()
			end
		end
		return function() end
	end, { union.isSquadIndicatorEnabled, setState2 })

	if union.isSquadIndicatorEnabled then
		if state2 ~= "" then
			v2 = tokens.Color.System.Success
		elseif state > 0 then
			v2 = tokens.Color.System.Contrast
		end
	end

	local v3 = if union.isSquadIndicatorEnabled then v2 else state > 0

	local mappedSignal = MappedSignal.new(InExperienceAppChatModal.default.visibilitySignal.Event, function(_)
		return InExperienceAppChatModal:getVisible()
	end)

	local mappedSignal2 = useMappedSignal(mappedSignal)

	local subMenu = React.useContext(SubMenuContext)
	local function getTransparency(transparency: number) -- 3 equivalent calls inferred from this helper
		if subMenu then
			return (subMenu:map(function(value)
				return transparency + (1 - transparency) * (1 - value)
			end))
		end
		return transparency
	end

	local v4
	if FFlagEnableChatIconUnibarDropdownFixEnabled then
		local transparency = tokens.Color.Content.Default.Transparency
		if subMenu then
			v4 = subMenu:map(function(value)
				return {
					Color3 = tokens.Color.Content.Default.Color3,
					Transparency = transparency + (1 - transparency) * (1 - value),
				}
			end)
		else
			v4 = tokens.Color.Content.Default
		end
	end
	return React.createElement(Foundation.View, {
		Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE),
	}, {
		Icon = React.createElement(Foundation.Icon, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			name = appChatNavbarItemConfig.icon,
			variant =
				if mappedSignal2 then Foundation.Enums.IconVariant.Filled else Foundation.Enums.IconVariant.Regular,
			style = if FFlagEnableChatIconUnibarDropdownFixEnabled then v4 else nil,
		}),
		Badge = if v3
			then React.createElement(Foundation.View, {
				Position = UDim2.new(1, -tokens.Stroke.Thicker, 0, tokens.Stroke.Thicker),
				backgroundStyle = if union.isSquadIndicatorEnabled
					then {
						Color3 = v2.Color3,
						Transparency = getTransparency(v2.Transparency), -- inferred equivalent call
					}
					else {
						Color3 = tokens.Color.System.Contrast.Color3,
						Transparency = getTransparency(tokens.Color.System.Contrast.Transparency), -- inferred equivalent call
					},
				stroke = {
					Color = tokens.Color.Surface.Surface_0.Color3,
					Transparency = getTransparency(tokens.Color.Surface.Surface_0.Transparency), -- inferred equivalent call
					Thickness = tokens.Stroke.Thicker,
				},
				tag = {
					["anchor-top-right radius-circle size-200"] = true,
					["stroke-thicker"] = not FFlagEnableChatIconUnibarDropdownFixEnabled,
				},
				ZIndex = 2,
			})
			else nil,
	})
end

return ConnectIcon