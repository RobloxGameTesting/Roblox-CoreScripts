local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local VRService = game:GetService("VRService")
local AppStorageService = game:GetService("AppStorageService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)
local Signal = AppCommonLib.Signal

local withStyle = UIBlox.Core.Style.withStyle
local Badge = UIBlox.App.Indicator.Badge
local BadgeStates = UIBlox.App.Indicator.Enum.BadgeStates
local Images = UIBlox.App.ImageSet.Images

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local ChatSelector = require(RobloxGui.Modules.ChatSelector)
local TenFootInterface = require(RobloxGui.Modules.TenFootInterface)

local IconButton = require(script.Parent.IconButton)

local Package = script.Parent.Parent.Parent
local Analytics = require(Package.Analytics)
local fFlagEnableTopBarAnalytics = require(Package.Flags.GetFFlagEnableTopBarAnalytics)()
local SetKeepOutArea = require(Package.Actions.SetKeepOutArea)
local RemoveKeepOutArea = require(Package.Actions.RemoveKeepOutArea)
local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeKeepOutAreas = CoreGuiCommon.Flags.FFlagTopBarSignalizeKeepOutAreas
local Constants = require(Package.Constants)

local ChatIconFtuxTooltip = require(script.Parent.ChatIconFtuxTooltip)
local getExperienceChatVisualConfig = require(CorePackages.Workspace.Packages.ExpChat).getExperienceChatVisualConfig
game:DefineFastInt("InExperienceChatTooltipShowDelayMs", 1000)
game:DefineFastInt("InExperienceChatTooltipDismissDelayMs", 7000)

local gameSettings = UserSettings().GameSettings

local function shouldShowEmptyBadge(): boolean -- 2 equivalent calls inferred from this helper
	return game:GetService("TextChatService").ChatVersion == Enum.ChatVersion.TextChatService
end

local ChatIcon = Roact.PureComponent:extend("ChatIcon")

ChatIcon.validateProps = t.strictInterface({
	layoutOrder = t.integer,

	chatVisible = t.boolean,
	unreadMessages = t.integer,

	topBarEnabled = t.boolean,
	chatEnabled = t.boolean,

	setKeepOutArea = if FFlagTopBarSignalizeKeepOutAreas then nil else t.callback,
	removeKeepOutArea = if FFlagTopBarSignalizeKeepOutAreas then nil else t.callback,
})

function ChatIcon:init()
	self.buttonRef = Roact.createRef()

	function self.chatIconActivated()
		ChatSelector:ToggleVisibility()
		gameSettings.ChatVisible = ChatSelector:GetVisibility()
		if fFlagEnableTopBarAnalytics then
			Analytics.default:onChatButtonActivated(gameSettings.ChatVisible)
		end
	end

	if FFlagTopBarSignalizeKeepOutAreas then
		self.keepOutAreasStore = CoreGuiCommon.Stores.GetKeepOutAreasStore(false)
	end
end

function ChatIcon:render()
	return withStyle(function(_)
		local visible = self.props.topBarEnabled
			and self.props.chatEnabled
			and not TenFootInterface:IsEnabled()
			and not VRService.VREnabled

		local experienceChatVisualConfig = getExperienceChatVisualConfig()
		local iconSize = experienceChatVisualConfig.iconSize
		local icon = Images[experienceChatVisualConfig.icon.on]
		if not self.props.chatVisible then
			icon = Images[experienceChatVisualConfig.icon.off]
		end

		local function fn(current)
			if visible and current then
				if FFlagTopBarSignalizeKeepOutAreas then
					self.keepOutAreasStore.setKeepOutArea(
						Constants.ChatIconKeepOutAreaId,
						current.AbsolutePosition,
						current.AbsoluteSize
					)
				else
					self.props.setKeepOutArea(
						Constants.ChatIconKeepOutAreaId,
						current.AbsolutePosition,
						current.AbsoluteSize
					)
				end
			elseif FFlagTopBarSignalizeKeepOutAreas then
				self.keepOutAreasStore.removeKeepOutArea(Constants.ChatIconKeepOutAreaId)
			else
				self.props.removeKeepOutArea(Constants.ChatIconKeepOutAreaId)
			end
		end

		local function fn2(current)
			if current then
				self.buttonRef.current = current
				fn(self.buttonRef.current)
			end
		end
		if self.buttonRef.current then
			fn(self.buttonRef.current)
		end

		local background = Roact.createElement(IconButton, {
			icon = icon,
			iconSize = iconSize,
			onActivated = self.chatIconActivated,
			[Roact.Change.AbsoluteSize] = fn,
			[Roact.Change.AbsolutePosition] = fn,
			[Roact.Ref] = fn2,
		})

		return Roact.createElement("TextButton", {
			Text = "",
			Visible = visible,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 44, 1, 0),
			LayoutOrder = self.props.layoutOrder,
			Selectable = false,
		}, {
			Background = background,
			BadgeContainer = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
			}, {
				Badge = self.props.unreadMessages > 0 and Roact.createElement(Badge, {
					position = UDim2.fromOffset(
						18,
						if shouldShowEmptyBadge() then 6 else 2 -- inferred equivalent call
					),

					anchorPoint = Vector2.new(0, 0),
					hasShadow = false,

					value = shouldShowEmptyBadge() and BadgeStates.isEmpty or self.props.unreadMessages, -- inferred equivalent call
				}),
			}),
		})
	end)
end

local function mapStateToProps(data)
	return {
		chatVisible = data.chat.visible,
		unreadMessages = data.chat.unreadMessages,

		topBarEnabled = data.displayOptions.topbarEnabled,
		chatEnabled = data.coreGuiEnabled[Enum.CoreGuiType.Chat],
	}
end

local function mapDispatchToProps(callback)
	if FFlagTopBarSignalizeKeepOutAreas then
		return {}
	end
	return {
		setKeepOutArea = function(chatIconKeepOutAreaId, absolutePosition, absoluteSize)
			return callback(SetKeepOutArea(chatIconKeepOutAreaId, absolutePosition, absoluteSize))
		end,
		removeKeepOutArea = function(chatIconKeepOutAreaId)
			return callback(RemoveKeepOutArea(chatIconKeepOutAreaId))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(
	mapStateToProps,
	if FFlagTopBarSignalizeKeepOutAreas then nil else mapDispatchToProps
)(ChatIcon)