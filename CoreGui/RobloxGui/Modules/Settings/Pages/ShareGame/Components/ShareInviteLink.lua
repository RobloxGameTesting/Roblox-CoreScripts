local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local UserInputService = game:GetService("UserInputService")

local default = require(CorePackages.Workspace.Packages.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local ShareGame = RobloxGui.Modules.Settings.Pages.ShareGame
local ReducerDependencies = require(CorePackages.Workspace.Packages.NotificationsCommon).ReducerDependencies
local Constants = require(ShareGame.Constants)
local ShareButton = require(ShareGame.Components.ShareButton)
local getTranslator = require(ShareGame.getTranslator)
local translator = getTranslator()
local ShareInviteLinkMapDispatchToProps = require(ShareGame.Components.ShareInviteLinkMapDispatchToProps)
local ShareInviteLinkMapStateToProps = require(ShareGame.Components.ShareInviteLinkMapStateToProps)
local ShareLinksRodux = ReducerDependencies.ShareLinksRodux
local RoduxNetworking = ReducerDependencies.RoduxNetworking
local NetworkStatus = RoduxNetworking.Enum.NetworkStatus
local Theme = require(RobloxGui.Modules.Settings.Theme)

local GetFFlagEnableNewInviteMenu = require(RobloxGui.Modules.Flags.GetFFlagEnableNewInviteMenu)

local ShareInviteLink = Roact.PureComponent:extend("ShareInviteLink")

local offset = 12
local offset2 = 8
local xOffset = 69
if GetFFlagEnableNewInviteMenu() then
	offset = 16
	offset2 = 12
	xOffset = 66
end

local color = Color3.fromRGB(79, 84, 95)
local formatted = translator:FormatByKey("Feature.SocialShare.Action.Share")
local translatorFormatted = translator:FormatByKey("Feature.SocialShare.Label.Copied")

local platform = UserInputService:GetPlatform()

ShareInviteLink.defaultProps = {
	externalContentSharingProtocol = default,
	isDesktopClient = platform == Enum.Platform.Windows
		or platform == Enum.Platform.OSX
		or platform == Enum.Platform.UWP,
}

function ShareInviteLink:init()
	self.state = { showCopiedText = false }

	function self.displayShareSheet(shareInviteLink)
		local props = self.props
		if props.externalContentSharingProtocol then
			props.externalContentSharingProtocol:shareUrl({
				url = shareInviteLink.shortUrl,
				context = "V1Menu",
			})

			if props.isDesktopClient then
				self:setState({ showCopiedText = true })

				task.delay(1, function()
					self:setState({ showCopiedText = false })
				end)
			end
		end
	end
end

function ShareInviteLink:didUpdate(p)
	local props = self.props

	if p.shareInviteLink == nil and self.props.shareInviteLink ~= nil then
		local linkType = ShareLinksRodux.Enums.LinkType.ExperienceInvite.rawValue()
		local linkId = self.props.shareInviteLink.linkId

		self.props.analytics:linkGenerated({ linkType = linkType, linkId = linkId })

		self.displayShareSheet(props.shareInviteLink)
	end
end

function ShareInviteLink:render()
	local size = self.props.size
	local layoutOrder = self.props.layoutOrder
	local deviceLayout = self.props.deviceLayout
	local zIndex = self.props.zIndex
	local entry = Constants.LayoutSpecific[deviceLayout]

	local function onShare()
		local props = self.props

		self.props.analytics:onShareButtonClick()
		if self.props.shareInviteLink == nil then
			self.props.fetchShareInviteLink()
		else
			self.displayShareSheet(props.shareInviteLink)
		end
	end

	return Roact.createElement("Frame", {
		Size = size,
		Position = self.props.position,
		LayoutOrder = layoutOrder,
		BackgroundColor3 = Theme.color("PlayerRowFrame", color),
		BackgroundTransparency = Theme.transparency("PlayerRowFrame", 0),
		ZIndex = zIndex,
		BorderSizePixel = 0,
	}, {
		Corner = Roact.createElement("UICorner", { CornerRadius = Theme.MenuContainerCornerRadius }),
		UIPadding = Roact.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, offset),
			PaddingRight = UDim.new(0, offset),
			PaddingTop = UDim.new(0, offset2),
			PaddingBottom = UDim.new(0, offset2),
		}),
		UIListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Title = Roact.createElement("TextLabel", {
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 0,
			Text = translator:FormatByKey("Feature.SocialShare.Label.ShareServerLink"),
			Size = UDim2.new(1, -xOffset, 1, 0),
			TextSize = Theme.textSize(entry.PAGE_TITLE_TEXT_SIZE, "ShareLinkTitle"),
			TextColor3 = Constants.Color.WHITE,
			Font = Theme.font(Enum.Font.SourceSansSemibold, "Semibold"),
		}),
		ShareButton = Roact.createElement(ShareButton, {
			size = UDim2.new(0, xOffset, 1, 0),
			layoutOrder = 1,
			onShare = onShare,
			text = if self.state.showCopiedText then translatorFormatted else formatted,
			isEnabled = self.props.fetchShareInviteLinkNetworkStatus ~= NetworkStatus.Fetching
				and not self.state.showCopiedText,
		}),
	})
end

ShareInviteLink = RoactRodux.connect(ShareInviteLinkMapStateToProps, ShareInviteLinkMapDispatchToProps)(ShareInviteLink)

return ShareInviteLink