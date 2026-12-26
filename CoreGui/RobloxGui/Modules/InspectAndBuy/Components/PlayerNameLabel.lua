local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local Package = script.Parent.Parent
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local Colors = require(Package.Colors)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local VerifiedBadges = require(CorePackages.Workspace.Packages.VerifiedBadges)
local UserLib = require(CorePackages.Workspace.Packages.UserLib)

local InspectAndBuyContext = require(Package.Components.InspectAndBuyContext)

local PlayerNameLabel = Roact.PureComponent:extend("PlayerNameLabel")

local verified = VerifiedBadges.emoji.verified

function PlayerNameLabel:render()
	local locale = self.props.locale
	local view = self.props.view
	local playerName = self.props.playerName
	local playerId = tonumber(self.props.playerId)
	local player = playerId and Players:GetPlayerByUserId(playerId)
	local playerVerified = if player then UserLib.Utils.isPlayerVerified(player) else false

	local text = if playerName == "" then ""
		elseif playerVerified
		then RobloxTranslator:FormatByKeyForLocale("InGame.InspectMenu.Label.VerifiedAvatar", locale, {
			PLAYER_NAME = playerName,
			VERIFIED_BADGE = verified,
		})
		else RobloxTranslator:FormatByKeyForLocale("InGame.InspectMenu.Label.Avatar", locale, {
			PLAYER_NAME = playerName,
		})

	return Roact.createElement(InspectAndBuyContext.Consumer, {
		render = function(byView)
			local entry = byView[view]
			local v = entry.AvatarHeadShotSize + entry.BorderPaddingSize * 2 + 10

			return Roact.createElement("TextLabel", {
				Size = UDim2.new(1, -v, 0, entry.TopSizeY),
				BackgroundTransparency = 1,
				TextColor3 = Colors.White,
				TextScaled = true,
				Text = text,
				TextSize = 36,
				Font = AppFonts.default:getBlack(),
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 2,
			}, {
				TextSizeConstraint = Roact.createElement("UITextSizeConstraint", {
					MaxTextSize = 36,
				}),
			})
		end,
	})
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	return {
		view = data.view,
		playerName = data.playerName,
		playerId = data.playerId,
		locale = data.locale,
	}
end)(PlayerNameLabel)