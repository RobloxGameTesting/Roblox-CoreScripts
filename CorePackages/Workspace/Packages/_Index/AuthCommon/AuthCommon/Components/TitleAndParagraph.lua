local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Roact = require(parent.Roact)
local React = require(parent.React)
local RoactRodux = require(parent.RoactRodux)
local withLocalization = require(parent.Localization).withLocalization

local UIBlox = require(parent.UIBlox)
local withStyle = UIBlox.Style.withStyle

local ArgCheck = require(parent.ArgCheck)
local FitChildren = require(AuthCommon.Components.FitChildren)
local FitTextLabel = require(AuthCommon.Components.FitTextLabel)
local formFactor = require(parent.FormFactor).Enums.FormFactor

local TitleAndParagraph = Roact.PureComponent:extend("TitleAndParagraph")

local RegisterAuditContent = require(AuthCommon.Components.RegisterAuditContent)

local SharedFlags = require(parent.SharedFlags)
local GetFFlagEnableAuditForSinglePageSignUp = SharedFlags.GetFFlagEnableAuditForSinglePageSignUp
local GetFFlagEnableAuditForSso = SharedFlags.GetFFlagEnableAuditForSso

TitleAndParagraph.defaultProps = {
	layoutOrder = 0,
	textXAlignment = Enum.TextXAlignment.Left,
	paragraphTextKeys = {},
	paragraphTextArgs = {},
}

function TitleAndParagraph:init()
	self.parametersCache = {}
end

function TitleAndParagraph:getCachedParameters(text: string, paragraphTextKey)
	if type(paragraphTextKey) ~= "table" then
		return nil
	end

	local parameter = self.parametersCache[text]
	if parameter then
		return parameter
	end

	local texts = {}
	for k, item in pairs(paragraphTextKey) do
		if type(k) == "string" then
			texts[k] = tostring(item)
		end
	end

	self.parametersCache[text] = texts
	return texts
end

local function fn(p): string -- 2 equivalent calls inferred from this helper
	return "paragraphText" .. tostring(p)
end

local function fn2(p): string -- 2 equivalent calls inferred from this helper
	return "paragraphTextTemplate" .. tostring(p)
end

function TitleAndParagraph:render()
	local props = self.props
	local propsFormFactor = props.formFactor

	local layoutOrder = props.layoutOrder
	local titleTextKey = props.titleTextKey
	local paragraphTextKeys = props.paragraphTextKeys

	local width = props.width
	local textXAlignment = props.textXAlignment

	ArgCheck.isType(paragraphTextKeys, "table", "TitleAndParagraph expects paragraphTextKeys to be a table.")

	local udim = UDim2.new(1, 0, 0, 0)
	if width then
		udim = UDim2.new(0, width, 0, 0)
	end

	local v = { titleText = titleTextKey }
	for i, paragraphTextKey in ipairs(paragraphTextKeys) do
		v[fn(i)] = paragraphTextKey -- inferred equivalent call

		if
			GetFFlagEnableAuditForSso()
			and GetFFlagEnableAuditForSinglePageSignUp()
			and props.enableAuditContentCapture
			and type(paragraphTextKey) == "table"
		then
			v[fn2(i)] = paragraphTextKey[1] -- inferred equivalent call
		end
	end

	if
		not GetFFlagEnableAuditForSso()
		and GetFFlagEnableAuditForSinglePageSignUp()
		and props.enableAuditContentCapture
	then
		v.verificationLinkingTextTemplate = "Authentication.SignUp.Description.VerificationLinkingText.VariableButtonName"
	end

	return withLocalization(v)(function(texts)
		return withStyle(function(p)
			local textSize = p.Font.BaseSize * p.Font.Title.RelativeSize
			local font = p.Font.Title.Font

			local offset = 12

			local textSize2 = p.Font.BaseSize * p.Font.Body.RelativeSize
			local bodyFont = p.Font.Body.Font

			if propsFormFactor == formFactor.COMPACT then
				textSize = p.Font.BaseSize * p.Font.Title.RelativeMinSize
				offset = 5
				textSize2 = p.Font.BaseSize * p.Font.Body.RelativeMinSize
			end

			local layoutOrder2 = 0
			local children = {
				Layout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, offset),
				}),
				Title = texts.titleText and Roact.createElement(FitTextLabel, {
					LayoutOrder = layoutOrder2,
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					TextXAlignment = textXAlignment,
					TextYAlignment = Enum.TextYAlignment.Top,
					Text = texts.titleText,
					TextSize = textSize,
					Font = font,
					TextColor3 = p.Theme.SystemPrimaryDefault.Color,
					TextTransparency = p.Theme.SystemPrimaryDefault.Transparency,
					Size = UDim2.new(1, 0, 0, 0),
					fitAxis = FitChildren.FitAxis.Height,
					TextWrapped = true,
				}),
			}

			for i, paragraphTextKey in ipairs(paragraphTextKeys) do
				layoutOrder2 += 1
				local result = fn(i) -- inferred equivalent call
				local text = texts[result]
				children[result] = Roact.createElement(FitTextLabel, {
					LayoutOrder = layoutOrder2,
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					TextXAlignment = textXAlignment,
					TextYAlignment = Enum.TextYAlignment.Top,
					Text = text,
					TextSize = textSize2,
					Font = bodyFont,
					TextColor3 = p.Theme.TextDefault.Color,
					TextTransparency = p.Theme.TextDefault.Transparency,
					Size = UDim2.new(1, 0, 0, 0),
					fitAxis = FitChildren.FitAxis.Height,
					TextWrapped = true,
				})

				if
					not (
						GetFFlagEnableAuditForSinglePageSignUp()
						and props.enableAuditContentCapture
						and RegisterAuditContent
						and text
					)
				then
					continue
				end

				local text2 = "AuditContent_" .. result

				local translationKey
				if type(paragraphTextKey) == "table" then
					translationKey = paragraphTextKey[1]
				else
					translationKey = paragraphTextKey
				end

				local translatedSourceString
				if type(paragraphTextKey) == "table" then
					translatedSourceString =
						if GetFFlagEnableAuditForSso() then texts[fn2(i)] else texts.verificationLinkingTextTemplate -- inferred equivalent call
				else
					translatedSourceString = text
				end

				children[text2] = Roact.createElement(RegisterAuditContent, {
					translationKey = translationKey,
					translatedSourceString = translatedSourceString,
					parameters = self:getCachedParameters(text2, paragraphTextKey),
				})
			end

			return Roact.createElement(FitChildren.FitFrame, {
				LayoutOrder = layoutOrder,
				Size = udim,
				fitAxis = FitChildren.FitAxis.Height,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
			}, children)
		end)
	end)
end

TitleAndParagraph = RoactRodux.connect(function(p, _)
	return { formFactor = p.FormFactor }
end)(TitleAndParagraph)

return TitleAndParagraph