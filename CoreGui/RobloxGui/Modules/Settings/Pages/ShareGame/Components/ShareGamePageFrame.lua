local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local RobloxGui = CoreGui:WaitForChild("RobloxGui", math.huge)

local Constants = require(CorePackages.Workspace.Packages.CoreScriptsCommon).Constants
local Modules = CoreGui.RobloxGui.Modules
local ShareGame = Modules.Settings.Pages.ShareGame
local Promise = require(CorePackages.Packages.Promise)
local Utility = require(RobloxGui.Modules.Settings.Utility)

local GetFFlagEnableNewInviteMenu = require(Modules.Flags.GetFFlagEnableNewInviteMenu)

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local RoactAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy).RoactAppPolicy

local httpRequest = require(Modules.Common.httpRequest)

local Header = require(ShareGame.Components.Header)
local ConversationList = require(ShareGame.Components.ConversationList)
local ShareGameConstants = require(ShareGame.Constants)
local ShareInviteLink = require(ShareGame.Components.ShareInviteLink)
local GetGameNameAndDescription = require(CorePackages.Workspace.Packages.GameDetailRodux).GetGameNameAndDescription

local BackButton = require(ShareGame.Components.BackButton)

local SetGameInfoCreated = require(ShareGame.Actions.SetGameInfoCreated)

local v = 10
local yOffset = 44
if GetFFlagEnableNewInviteMenu() then
	v = 16
	yOffset = 52
end

local ShareGamePageFrame = Roact.PureComponent:extend("ShareGamePageFrame")

local ErrorToaster = require(ShareGame.Components.ErrorToaster)

function ShareGamePageFrame:init()
	self.state = { serverType = nil }
end

function ShareGamePageFrame:shouldShowInviteLink(gameInfo): boolean
	if
		self.props.experienceInviteShareLinkEnabled
		and self.state.serverType == Constants.STANDARD_SERVER
		and Utility:IsExperienceOlderThanOneWeek(gameInfo)
	then
		return true
	end

	return false
end

function ShareGamePageFrame:didMount()
	self.props.fetchGameInfo()
	if self.state.serverType == nil then
		Promise.try(function()
			local getServerType = RobloxReplicatedStorage:WaitForChild("GetServerType", math.huge)
			return getServerType:InvokeServer()
		end):andThen(function(serverType)
			self:setState({ serverType = serverType })
		end)
	end
end

function ShareGamePageFrame:render()
	local analytics = self.props.analytics
	local deviceLayout = self.props.deviceLayout
	local zIndex = self.props.zIndex
	local closePage = self.props.closePage
	local searchAreaActive = self.props.searchAreaActive
	local searchText = self.props.searchText

	local entry = ShareGameConstants.LayoutSpecific[deviceLayout]
	local HEADER_HEIGHT = entry.HEADER_HEIGHT
	local flag = deviceLayout == ShareGameConstants.DeviceLayout.DESKTOP
	local iconType = not flag and BackButton.IconType.Arrow or BackButton.IconType.None
	local toggleSearchIcon = not flag

	local isVisible = self.props.isVisible
	local shouldShowInviteLink = self:shouldShowInviteLink(self.props.gameInfo)
	local v2 = 0
	local yOffset2 = 0
	if shouldShowInviteLink then
		v2 -= yOffset
		yOffset2 = 10
	end

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		ZIndex = zIndex,
		AutoLocalize = false,
	}, {
		toasterPortal = Roact.createElement(Roact.Portal, { target = CoreGui }, {
			Toaster = Roact.createElement(ErrorToaster),
		}),

		Header = Roact.createElement(Header, {
			deviceLayout = deviceLayout,
			size = UDim2.new(1, 0, 0, HEADER_HEIGHT),
			position = UDim2.new(0, 0, 0, -HEADER_HEIGHT),
			layoutOrder = 0,
			zIndex = zIndex,
			closePage = closePage,
			searchAreaActive = searchAreaActive,
			toggleSearchIcon = toggleSearchIcon,
			iconType = iconType,
			analytics = analytics,
		}),
		ShareInviteLink = shouldShowInviteLink and Roact.createElement(ShareInviteLink, {
			position = UDim2.new(0, 0, 0, yOffset2),
			analytics = analytics,
			deviceLayout = deviceLayout,
			size = UDim2.new(1, 0, 0, yOffset),
			layoutOrder = 1,
			zIndex = zIndex,
		}) or nil,
		ConversationList = Roact.createElement(ConversationList, {
			analytics = analytics,
			size = UDim2.new(1, 0, 1, entry.EXTEND_BOTTOM_SIZE - v + v2),
			topPadding = shouldShowInviteLink and v + yOffset + yOffset2 or v,

			layoutOrder = if shouldShowInviteLink then 2 else 1,
			zIndex = zIndex,
			searchText = searchText,
			isVisible = isVisible,
			trigger = "GameMenu",
		}),
	})
end

ShareGamePageFrame = RoactRodux.connect(function(p)
	return { gameInfo = p.GameInfo }
end, function(callback)
	return {
		fetchGameInfo = function()
			local result = httpRequest(HttpRbxApiService)
			GetGameNameAndDescription(result, game.GameId):andThen(function(p)
				callback(SetGameInfoCreated(p.Created))
			end)
		end,
	}
end)(ShareGamePageFrame)

ShareGamePageFrame = RoactAppPolicy.connect(function(p)
	return {
		experienceInviteShareLinkEnabled = p.getExperienceInviteShareLinkEnabled(),
	}
end)(ShareGamePageFrame)

return ShareGamePageFrame