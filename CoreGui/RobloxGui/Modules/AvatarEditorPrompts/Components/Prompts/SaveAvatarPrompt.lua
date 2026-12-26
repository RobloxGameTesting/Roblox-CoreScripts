local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)

local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local Package = script.Parent.Parent
local parent = Package.Parent

local HumanoidViewport = require(Package.HumanoidViewport)
local ItemsList = require(Package.ItemsList)

local SignalSaveAvatarPermissionDenied = require(parent.Thunks.SignalSaveAvatarPermissionDenied)
local PerformSaveAvatar = require(parent.Thunks.PerformSaveAvatar)

local GetConformedHumanoidDescription = require(parent.GetConformedHumanoidDescription)

local SaveAvatarPrompt = Roact.PureComponent:extend("SaveAvatarPrompt")

SaveAvatarPrompt.validateProps = t.strictInterface({
	gameName = t.string,
	screenSize = t.Vector2,
	humanoidDescription = t.instanceOf("HumanoidDescription"),
	rigType = t.enum(Enum.HumanoidRigType),

	performSaveAvatar = t.callback,
	signalSaveAvatarPermissionDenied = t.callback,
})

function SaveAvatarPrompt:init()
	self.mounted = false

	self:setState({
		conformedHumanoidDescription = nil,
		getConformedDescriptionFailed = false,
		itemListScrollable = false,
	})

	self.middleContentRef = Roact.createRef()
	self.contentSize, self.updateContentSize = Roact.createBinding(UDim2.new(1, 0, 0, 200))

	function self.onAlertSizeChanged(guiObject)
		local absoluteSize = guiObject.AbsoluteSize

		if not self.middleContentRef:getValue() then
			return
		end

		local y = self.middleContentRef:getValue().AbsoluteSize.Y
		local y2 = absoluteSize.Y - y
		local yOffset = self.props.screenSize.Y - 60 - y2

		local halfX = self.middleContentRef:getValue().AbsoluteSize.X / 2
		local v = halfX - 10 + 80

		if yOffset > v then
			yOffset = v
		end

		if y ~= yOffset then
			self.updateContentSize(UDim2.new(1, 0, 0, yOffset))
		end
	end

	function self.itemListScrollableUpdated(itemListScrollable, offset)
		if offset == self.contentSize:getValue().Y.Offset then
			self:setState({ itemListScrollable = itemListScrollable })
		end
	end

	function self.retryLoadDescription()
		self:setState({ getConformedDescriptionFailed = false })

		self:getConformedHumanoidDescription()
	end

	function self.renderAlertMiddleContent()
		local conformedHumanoidDescription = self.state.conformedHumanoidDescription
		local getConformedDescriptionFailed = self.state.getConformedDescriptionFailed

		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = self.contentSize,

			[Roact.Ref] = self.middleContentRef,
		}, {
			ItemsListFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.45, 1),
			}, {
				ItemsList = Roact.createElement(ItemsList, {
					humanoidDescription = conformedHumanoidDescription,
					retryLoadDescription = self.retryLoadDescription,
					loadingFailed = getConformedDescriptionFailed,
					itemListScrollableUpdated = self.itemListScrollableUpdated,
				}),
			}),

			HumanoidViewportFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.55, 1),
				Position = UDim2.fromScale(0.45, 0),
				LayoutOrder = 2,
			}, {
				UIPadding = Roact.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 5),
					PaddingRight = UDim.new(0, 5),
				}),

				HumanoidViewport = Roact.createElement(HumanoidViewport, {
					humanoidDescription = conformedHumanoidDescription,
					loadingFailed = getConformedDescriptionFailed,
					retryLoadDescription = self.retryLoadDescription,
					rigType = self.props.rigType,
				}),
			}),

			UISizeConstraint = Roact.createElement("UISizeConstraint", {
				MaxSize = self.contentMaxSize,
			}),
		})
	end
end

function SaveAvatarPrompt:render()
	return Roact.createElement(InteractiveAlert, {
		title = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.SaveAvatarPromptTitle"),
		bodyText = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.SaveAvatarPromptText", {
			RBX_NAME = self.props.gameName,
		}),
		buttonStackInfo = {
			buttons = {
				{
					props = {
						onActivated = self.props.signalSaveAvatarPermissionDenied,
						text = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.SaveAvatarPromptNo"),
					},
					isDefaultChild = true,
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = self.props.performSaveAvatar,
						text = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.SaveAvatarPromptYes"),
					},
					isDefaultChild = false,
				},
			},
		},
		position = UDim2.fromScale(0.5, 0.5),
		screenSize = self.props.screenSize,
		middleContent = self.renderAlertMiddleContent,
		onAbsoluteSizeChanged = self.onAlertSizeChanged,
		isMiddleContentFocusable = self.state.itemListScrollable,
	})
end

function SaveAvatarPrompt:getConformedHumanoidDescription(humanoid)
	GetConformedHumanoidDescription(humanoid, true):andThen(function(conformedHumanoidDescription)
		if not self.mounted then
			return
		end

		self:setState({ conformedHumanoidDescription = conformedHumanoidDescription })
	end, function(_)
		if not self.mounted then
			return
		end

		self:setState({ getConformedDescriptionFailed = true })
	end)
end

function SaveAvatarPrompt:didMount()
	self.mounted = true

	self:getConformedHumanoidDescription(self.props.humanoidDescription)
end

function SaveAvatarPrompt:didUpdate(p, _)
	if self.props.humanoidDescription ~= p.humanoidDescription then
		self:setState({
			conformedHumanoidDescription = Roact.None,
			getConformedDescriptionFailed = false,
		})

		self:getConformedHumanoidDescription(self.props.humanoidDescription)
	end
end

function SaveAvatarPrompt:willUnmount()
	self.mounted = false
end

local function mapStateToProps(data)
	return {
		gameName = data.gameName,
		screenSize = data.screenSize,
		humanoidDescription = data.promptInfo.humanoidDescription,
		rigType = data.promptInfo.rigType,
	}
end

local function mapDispatchToProps(callback)
	return {
		signalSaveAvatarPermissionDenied = function()
			return callback(SignalSaveAvatarPermissionDenied)
		end,

		performSaveAvatar = function()
			return callback(PerformSaveAvatar)
		end,
	}
end

return RoactRodux.connect(mapStateToProps, mapDispatchToProps)(SaveAvatarPrompt)