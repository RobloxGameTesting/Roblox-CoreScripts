local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Roact = require(parent.Roact)
local React = require(parent.React)
local RoactRodux = require(parent.RoactRodux)
local RoactServices = require(parent.RoactServices).RoactServices
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking

local t = require(parent.t)
local tutils = require(parent.tutils)
local ArgCheck = require(parent.ArgCheck)

local UIBlox = require(parent.UIBlox)
local withStyle = UIBlox.Style.withStyle
local withLocalization = require(parent.Localization).withLocalization

local Foundation = require(parent.Foundation)
local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local IconVariant = Foundation.Enums.IconVariant

local FitChildren = require(AuthCommon.Components.FitChildren)
local FitTextLabel = require(AuthCommon.Components.FitTextLabel)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local GetImageData = require(parent.RobloxAppAssets).GetImageData

local Logger = require(AuthCommon.Components.Logger)

local IssueCondition = require(AuthCommon.Enums.IssueCondition)
local InputValidity = require(AuthCommon.Enums.InputValidity)

local binding = Roact.createBinding(0)

local interface = t.interface({
	validateFunction = t.callback,
	getIssueMessageList = t.callback,
	getDefaultIssues = t.callback,
})

local IssueTracker = Roact.PureComponent:extend("IssueTracker")

local SharedFlags = require(parent.SharedFlags)
local FFlagSignUpTrackFailedRequest = SharedFlags.FFlagSignUpTrackFailedRequest
local FFlagAuthValidatorStyleOverrides = SharedFlags.FFlagAuthValidatorStyleOverrides
local GetFFlagIssueTrackerUseFoundationIcon = require(AuthCommon.Flags.GetFFlagIssueTrackerUseFoundationIcon)

function IssueTracker:init()
	local props = self.props
	local validator = props.validator

	assert(interface(validator))

	local issueMessageList = validator.getIssueMessageList()
	local defaultIssues = validator.getDefaultIssues()

	local listOfIssuesOnDisplay = {}
	for k in pairs(issueMessageList) do
		local flag = false
		if defaultIssues[k] ~= IssueCondition.Hidden then
			flag = true
		end
		listOfIssuesOnDisplay[k] = flag
	end

	self.state = {
		listOfIssuesOnDisplay = listOfIssuesOnDisplay,
		issueMessageList = issueMessageList,
		issueCondition = defaultIssues,
		inputValidity = InputValidity.Unvalidated,
	}

	self.isMounted = false
	self.containerRef = Roact.createRef()

	function self.validateText()
		local props = self.props
		local networking = props.networking

		local textToValidate = props.textToValidate
		local validate = props.validate
		local validatorAdditionalProps = props.validatorAdditionalProps
		local issueCondition = self.state.issueCondition

		assert(interface(validator))

		local validateFunction = validator.validateFunction

		validate(networking, validateFunction, textToValidate, issueCondition, validatorAdditionalProps):andThen(
			function(data)
				spawn(function()
					local props = self.props
					local onTextValidated = props.onTextValidated
					local textToValidate = props.textToValidate
					local inputValidity = InputValidity.Invalid

					if self.isMounted and data.Input == textToValidate then
						if textToValidate == "" then
							inputValidity = InputValidity.Unvalidated
						elseif data.InputValid then
							inputValidity = InputValidity.Valid
						end

						if onTextValidated then
							if FFlagSignUpTrackFailedRequest then
								onTextValidated(data.Input, inputValidity, data.hasRequestFailed)
							else
								onTextValidated(data.Input, inputValidity)
							end
						end

						self:setState({
							issueCondition = data.IssueCondition,
							inputValidity = inputValidity,
						})

						local props2 = self.props
						local updateIssueCondition = props2.updateIssueCondition
						if updateIssueCondition then
							updateIssueCondition(data.IssueCondition)
						end
					end
				end)
			end,
			function(err)
				Logger:warning(string.format("Input issueTracker error: %s", tostring(err)))
				self:setState({ inputValidity = InputValidity.Unvalidated })
			end
		)
	end

	function self.updateListOfIssuesOnDisplay()
		local props = self.props
		local height = props.height

		local issueMessageList = self.state.issueMessageList
		local issueCondition = self.state.issueCondition

		local sum = 0
		local listOfIssuesOnDisplay = {}

		local keys = {}

		local indices = {}

		local dict = {}

		local children = self.containerRef.current and self.containerRef.current:GetChildren() or {}
		for _, guiObject in pairs(children) do
			if guiObject:IsA("GuiObject") then
				dict[guiObject.Name] = guiObject.AbsoluteSize.Y
			end
		end

		for key in pairs(issueMessageList) do
			listOfIssuesOnDisplay[key] = false

			local isProblematic = issueCondition[key] == IssueCondition.Problematic
			if issueCondition[key] == IssueCondition.Hidden then
				continue
			end
			local v = dict[key] or 0
			table.insert(keys, key)
			sum += v

			if not isProblematic then
				table.insert(indices, #keys)
			end
		end

		sum += (#keys - 1) * 5

		if height then
			for i = #indices, 1, -1 do
				if not (sum > height) then
					break
				end
				local index = indices[i]
				sum = sum - (dict[keys[index]] or 0) - 5
				table.remove(keys, index)
			end

			for i = #keys, 1, -1 do
				if not (sum > height) then
					break
				end
				sum = sum - (dict[keys[i]] or 0) - 5
				table.remove(keys, i)
			end
		end

		for _, key in pairs(keys) do
			listOfIssuesOnDisplay[key] = true
		end

		spawn(function()
			if self.isMounted and not tutils.shallowEqual(listOfIssuesOnDisplay, self.state.listOfIssuesOnDisplay) then
				self:setState({ listOfIssuesOnDisplay = listOfIssuesOnDisplay })
			end
		end)
	end
end

function IssueTracker:didMount()
	self.isMounted = true
	self.updateListOfIssuesOnDisplay()
end

function IssueTracker:willUnmount()
	self.isMounted = false
end

function IssueTracker:didUpdate(data, _)
	local props = self.props
	local validator = props.validator
	local validatorAdditionalProps = props.validatorAdditionalProps
	local textToValidate = props.textToValidate

	if validator ~= data.validator then
		ArgCheck.assert(validator == data.validator, "IssueTracker expects the validator to never change")
	end

	if
		textToValidate ~= data.textToValidate
		or not tutils.shallowEqual(validatorAdditionalProps, data.validatorAdditionalProps)
	then
		spawn(function()
			if FFlagSignUpTrackFailedRequest then
				local props = self.props
				task.wait(if props.debounceTime then props.debounceTime else 0.3)
			else
				wait(0.3)
			end
			local props = self.props
			local propsTextToValidate = props.textToValidate
			if textToValidate == propsTextToValidate then
				self.validateText()
			end
		end)
	end

	self.updateListOfIssuesOnDisplay()
end

function IssueTracker:render()
	local props = self.props
	local height = props.height

	local issueMessageList = self.state.issueMessageList
	local issueCondition = self.state.issueCondition

	local listOfIssuesOnDisplay = self.state.listOfIssuesOnDisplay

	return withStyle(function(p)
		local font = p.Font.CaptionBody.Font
		local textSize = p.Font.BaseSize * p.Font.CaptionBody.RelativeSize
		local v = props.contentTransparency
		local checkmarkTransparency = props.checkmarkTransparency or binding

		local v2 = if FFlagAuthValidatorStyleOverrides and props.colorContentOverride
			then props.colorContentOverride
			else p.Theme.TextDefault.Color

		if not v then
			local transparency = p.Theme.TextDefault.Transparency
			if transparency ~= self.textDefaultTransparency then
				self.textDefaultTransparency = transparency
				self.textDefaultTransparencyBinding = Roact.createBinding(transparency)
			end
			v = self.textDefaultTransparencyBinding
		end

		local joinedBindings = Roact.joinBindings({
			content = v,
			checkmark = checkmarkTransparency,
		})

		local keys = {}
		for key in pairs(issueMessageList) do
			table.insert(keys, key)
		end
		if props.sortProblematicIssues then
			table.sort(keys, function(a, b)
				return issueCondition[a] == IssueCondition.Problematic
					and issueCondition[b] ~= IssueCondition.Problematic
			end)
		end

		return withLocalization(issueMessageList)(function(texts)
			local children = {
				Roact.createElement("UIListLayout", {
					Padding = UDim.new(0, 5),
					SortOrder = Enum.SortOrder.LayoutOrder,
					[Roact.Change.AbsoluteContentSize] = self.updateListOfIssuesOnDisplay,
				}),
			}

			for layoutOrder, key in ipairs(keys) do
				local isProblematic = issueCondition[key] == IssueCondition.Problematic
				local v3 = isProblematic and self.state.inputValidity ~= InputValidity.Unvalidated

				children[key] = Roact.createElement(FitChildren.FitFrame, {
					Size = UDim2.new(1, 0, 0, 0),
					fitAxis = FitChildren.FitAxis.Height,
					BackgroundTransparency = 1,
					LayoutOrder = layoutOrder,
					Visible = listOfIssuesOnDisplay[key],
				}, {
					List = Roact.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						Padding = UDim.new(0, 7),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					CheckHolder = Roact.createElement("Frame", {
						Size = UDim2.new(0, 12, 0, 12),
						LayoutOrder = 1,
						BackgroundTransparency = 1,
					}, {
						CheckMark = if GetFFlagIssueTrackerUseFoundationIcon()
							then Roact.createElement(Icon, {
								name = if isProblematic then IconName.X else IconName.Check,
								variant = IconVariant.Filled,
								size = IconSize.XSmall,
								style = joinedBindings:map(function(value)
									return {
										Color3 = v3 and p.Theme.Alert.Color or v2,
										Transparency = (value.content - 1) * (1 - value.checkmark) + 1,
									}
								end),
								Position = UDim2.new(0.5, 0, 0.65, 0),
								AnchorPoint = Vector2.new(0.5, 0.5),
							})
							else Roact.createElement(ImageSetLabel, {
								BackgroundTransparency = 1,
								Image = if isProblematic
									then GetImageData("LuaApp/icons/navigation/close") or "LuaApp/icons/navigation/close"
									else GetImageData("LuaApp/icons/progress_small") or "LuaApp/icons/progress_small",
								ImageColor3 = v3 and p.Theme.Alert.Color or v2,
								ImageTransparency = joinedBindings:map(
									function(value)
										return (value.content - 1) * (1 - value.checkmark) + 1
									end
								),
								Size = UDim2.new(1, 0, 1, 0),
								Position = UDim2.new(0.5, 0, 0.65, 0),
								AnchorPoint = Vector2.new(0.5, 0.5),
							}),
					}),
					IssueLabel = Roact.createElement(FitTextLabel, {
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, 0),
						fitAxis = FitChildren.FitAxis.Height,
						BackgroundTransparency = 1,
						Text = texts[key],
						TextWrapped = true,
						Font = font,
						TextSize = textSize,
						TextColor3 = v3 and p.Theme.Alert.Color or v2,
						TextTransparency = v,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
				})
			end

			if height then
				return Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, height),
					BackgroundTransparency = 1,
					[Roact.Ref] = self.containerRef,
					Position = checkmarkTransparency:map(function(value)
						return UDim2.new(0, 19 * -value, 0, 0)
					end),
				}, children)
			end
			return Roact.createElement(FitChildren.FitFrame, {
				Size = UDim2.new(1, 0, 0, 0),
				fitAxis = FitChildren.FitAxis.Height,
				BackgroundTransparency = 1,
				[Roact.Ref] = self.containerRef,
				Position = checkmarkTransparency:map(function(value)
					return UDim2.new(0, 19 * -value, 0, 0)
				end),
			}, children)
		end)
	end)
end

IssueTracker = RoactRodux.connect(nil, function(callback)
	return {
		validate = function(p, callback2, p2, p3, p4)
			return callback(callback2(p, p2, p3, p4))
		end,
	}
end)(IssueTracker)

IssueTracker = RoactServices.connect({ networking = RoactNetworking })(IssueTracker)

return IssueTracker