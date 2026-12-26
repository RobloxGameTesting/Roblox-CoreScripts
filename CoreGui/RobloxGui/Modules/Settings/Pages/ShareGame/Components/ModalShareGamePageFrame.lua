local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Modules = CoreGui.RobloxGui.Modules

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local ShareGame = Modules.Settings.Pages.ShareGame
local Constants = require(ShareGame.Constants)
local GameInviteEvents = require(CorePackages.Workspace.Packages.GameInvite).GameInviteEvents
local Header = require(ShareGame.Components.Header)
local ConversationList = require(ShareGame.Components.ConversationList)
local ErrorToaster = require(ShareGame.Components.ErrorToaster)
local BackButton = require(ShareGame.Components.BackButton)
local Text = require(CorePackages.Workspace.Packages.AppCommonLib).Text
local Theme = require(RobloxGui.Modules.Settings.Theme)

local GetFFlagEnableNewInviteMenu = require(Modules.Flags.GetFFlagEnableNewInviteMenu)
local GetFFlagEnableNewInviteSendEndpoint = require(Modules.Flags.GetFFlagEnableNewInviteSendEndpoint)

local udim = UDim.new(0.8, 320)
local udim_2 = UDim.new(0.7, 500)

local udim_3 = UDim.new(0.8, 440)

local color = Color3.fromRGB(41, 41, 41)

local ModalShareGamePageFrame = Roact.PureComponent:extend("ModalShareGamePageFrame")
ModalShareGamePageFrame.defaultProps = { isVisible = true }

function ModalShareGamePageFrame:init()
	self.state = { promptMessageFitsFrame = true }

	function self.onCustomTextAreaSizeChange(guiObject)
		local deviceLayout = self.props.deviceLayout
		local entry = Constants.LayoutSpecific[deviceLayout]
		local promptMessage = self.props.promptMessage
		local textSize = Theme.textSize(entry.PAGE_TITLE_TEXT_SIZE)
		self:setState({
			promptMessageFitsFrame = promptMessage
				and Text.GetTextWidth(promptMessage, Theme.font(Enum.Font.SourceSans), textSize) < guiObject.AbsoluteSize.X,
		})
	end
	self.customTextAreaRef = Roact.createRef()

	function self.onClosePage()
		self.props.closePage()
		if self.props.onAfterClosePage then
			self.props.onAfterClosePage()
		end
	end
end

function ModalShareGamePageFrame:didMount()
	if GetFFlagEnableNewInviteMenu() and self.customTextAreaRef.current then
		self.onCustomTextAreaSizeChange(self.customTextAreaRef.current)
	end

	if GetFFlagEnableNewInviteSendEndpoint() and self.props.promptMessage and self.props.analytics then
		self.props.analytics:sendEvent(Constants.Triggers.DeveloperMultiple, GameInviteEvents.CustomTextShown)
	end
end

function ModalShareGamePageFrame:render()
	local analytics = self.props.analytics
	local deviceLayout = self.props.deviceLayout
	local zIndex = self.props.zIndex
	local searchAreaActive = self.props.searchAreaActive
	local searchText = self.props.searchText

	local isVisible = self.props.isVisible

	local fFlagEnableNewInviteMenu = GetFFlagEnableNewInviteMenu()
	local udim_4 = if fFlagEnableNewInviteMenu then udim_3 else udim
	local v = fFlagEnableNewInviteMenu
		and self.props.deviceInfo
		and self.props.deviceInfo.DeviceLayout == Constants.DeviceLayout.PHONE_LANDSCAPE

	local vector2 = Vector2.new(0.5, 0.5)
	local udim_5 = UDim2.new(udim_4.Scale, 0, udim_2.Scale, 0)
	local vector2_2 = Vector2.new(udim_4.Offset, udim_2.Offset)
	local udim_6 = UDim2.new(0.5, 0, 0.425, 0)
	if v then
		vector2 = Vector2.new(0.5, 1)
		udim_5 = UDim2.new(udim_4.Scale, 0, 1, 0)
		vector2_2 = Vector2.new(udim_4.Offset, math.huge)
		udim_6 = UDim2.new(0.5, 0, 1, 4)
	end

	local entry = Constants.LayoutSpecific[deviceLayout]
	local promptMessage = self.props.promptMessage
	local textSize = Theme.textSize(entry.PAGE_TITLE_TEXT_SIZE)
	local promptMessageFitsFrame = fFlagEnableNewInviteMenu and promptMessage and self.state.promptMessageFitsFrame
	local yOffset = if promptMessageFitsFrame then textSize + 10 else 10

	local v2 = if fFlagEnableNewInviteMenu then 40 + yOffset else 60

	return Roact.createElement("ImageButton", {
		AnchorPoint = vector2,
		BackgroundTransparency = 1,
		Image = "rbxasset://textures/ui/LuaChat/9-slice/btn-control-sm.png",
		ImageColor3 = color,
		ImageTransparency = 0.1,
		Modal = isVisible,
		Position = udim_6,
		Size = udim_5,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(Vector2.new(3, 3), Vector2.new(3, 3)),
	}, {
		sizeConstraint = Roact.createElement("UISizeConstraint", { MaxSize = vector2_2 }),
		uiPadding2 = Roact.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 15),
			PaddingRight = UDim.new(0, 15),
			PaddingBottom = UDim.new(0, 15),
		}),
		content = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			ZIndex = zIndex,
		}, {
			toasterPortal = Roact.createElement(Roact.Portal, { target = CoreGui }, {
				Toaster = Roact.createElement(ErrorToaster),
			}),

			Layout = Roact.createElement("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),

			Padding = if fFlagEnableNewInviteMenu
				then Roact.createElement("UIPadding", { PaddingTop = UDim.new(0, 10) })
				else nil,

			Header = Roact.createElement(Header, {
				deviceLayout = deviceLayout,
				size = UDim2.new(1, 0, 0, if fFlagEnableNewInviteMenu then 40 else 60),
				layoutOrder = 0,
				zIndex = zIndex,
				closePage = self.onClosePage,
				searchAreaActive = searchAreaActive,
				toggleSearchIcon = true,
				iconType = BackButton.IconType.Cross,
			}),
			CustomText = fFlagEnableNewInviteMenu and Roact.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, yOffset),
				TextYAlignment = Enum.TextYAlignment.Top,
				TextSize = textSize,
				TextColor3 = Constants.Color.WHITE,
				Font = Theme.font(Enum.Font.SourceSans),
				BackgroundTransparency = 1,
				Text = if promptMessageFitsFrame then promptMessage else "",
				[Roact.Change.AbsoluteSize] = self.onCustomTextAreaSizeChange,
				[Roact.Ref] = self.customTextAreaRef,
			}),
			ConversationList = Roact.createElement(ConversationList, {
				analytics = analytics,
				size = UDim2.new(1, 0, 1, -v2),
				topPadding = 10,
				layoutOrder = 1,
				zIndex = zIndex,
				searchText = searchText,
				entryHeight = 62,
				entryPadding = 18,
				isVisible = isVisible,
				trigger = Constants.Triggers.DeveloperMultiple,
				inviteMessageId = self.props.inviteMessageId,
				launchData = self.props.launchData,
			}),
		}),
	})
end

ModalShareGamePageFrame = RoactRodux.connect(function(p)
	return { deviceInfo = p.DeviceInfo }
end)(ModalShareGamePageFrame)

return ModalShareGamePageFrame