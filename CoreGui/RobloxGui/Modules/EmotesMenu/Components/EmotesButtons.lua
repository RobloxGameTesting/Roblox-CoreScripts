local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local parent = script.Parent
local parent2 = parent.Parent

local actions = parent2.Actions
local thunks = parent2.Thunks
local utility = parent2.Utility

local Constants = require(parent2.Constants)

local GetSegmentFromPosition = require(utility.GetSegmentFromPosition)

local FocusSegment = require(actions.FocusSegment)
local HideMenu = require(actions.HideMenu)
local PlayEmote = require(thunks.PlayEmote)

local EmotesButtons = Roact.PureComponent:extend("EmotesButtons")

local function positionInsideOuterCircle(guiObject, vector2): boolean -- 1 equivalent call inferred from this helper
	local halfX = guiObject.AbsoluteSize.X / 2
	local maxDistance = halfX * Constants.InnerCircleSizeRatio

	return vector2.Magnitude > maxDistance and vector2.Magnitude < halfX
end

local function getSegmentFromInput(guiObject, p)
	local vector2 = Vector2.new(p.Position.X, p.Position.Y)
	vector2 -= guiObject.AbsolutePosition
	vector2 -= guiObject.AbsoluteSize / 2

	vector2 = Vector2.new(vector2.X, -vector2.Y)
	if not positionInsideOuterCircle(guiObject, vector2) then -- inferred equivalent call
		return 0
	end

	return GetSegmentFromPosition(vector2)
end

local function getRandomAssetId(list) -- 2 equivalent calls inferred from this helper
	if #list == 0 then
		return
	end

	local randomValue = math.random(1, #list)
	return list[randomValue]
end

local function getEmoteImage(randomAssetId) -- 1 equivalent call inferred from this helper
	return Constants.EmotesImage:format(randomAssetId)
end

function EmotesButtons:render()
	local currentEmotes = self.props.emotesPage.currentEmotes
	local emotesInfo = self.props.emotesPage.emotesInfo
	local children = {}

	for i, currentEmote in pairs(currentEmotes) do
		local list = emotesInfo[currentEmote]

		if i > Constants.EmotesPerPage then
			warn("EmotesMenu: Number of emotes in page exceeds max emotes per page")
			break
		end

		local degrees = 360 / Constants.EmotesPerPage * (i - 1) + Constants.SegmentsStartRotation
		local halfInnerCircleSizeRatio = Constants.InnerCircleSizeRatio / 2

		local v = (1 - Constants.InnerCircleSizeRatio) / 2
		local difference = v - Constants.SlotNumberSize - Constants.ImageOutsidePadding

		local difference2 = difference / 2 + Constants.SlotNumberSize - Constants.ImageOutsidePadding / 2

		local cos = math.cos(math.rad(degrees))
		local product = halfInnerCircleSizeRatio * cos

		local product2 = difference2 * cos
		local xScale = 0.5 + product + product2

		local sin = math.sin(math.rad(degrees))
		local product3 = halfInnerCircleSizeRatio * sin

		local product4 = difference2 * sin
		local yScale = 0.5 + product3 + product4
		local randomAssetId = getRandomAssetId(list) -- inferred equivalent call
		local emoteImage = getEmoteImage(randomAssetId) -- inferred equivalent call

		children[i] = Roact.createElement("ImageLabel", {
			Image = emoteImage,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(xScale, 0, yScale, 0),
			Size = UDim2.new(difference, 0, difference, 0),
			BackgroundTransparency = 1,
			ZIndex = 2,
		}, {
			AsspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
		})
	end

	return Roact.createElement("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundTransparency = 1,
		Text = "",

		[Roact.Event.InputChanged] = function(guiObject, input)
			local userInputType = input.UserInputType

			if userInputType == Enum.UserInputType.MouseMovement or userInputType == Enum.UserInputType.Touch then
				local segment = getSegmentFromInput(guiObject, input)

				if segment == self.props.emotesWheel.focusedSegmentIndex then
					return
				end

				if self.props.emotesPage.currentEmotes[segment] then
					self.props.focusSegment(segment)
				else
					self.props.focusSegment(0)
				end
			end
		end,

		[Roact.Event.Activated] = function(guiObject, p)
			local segment = getSegmentFromInput(guiObject, p)
			if segment == 0 then
				self.props.hideMenu()
				return
			end

			local currentEmote = self.props.emotesPage.currentEmotes[segment]
			if not currentEmote then
				return
			end

			local list = self.props.emotesPage.emotesInfo[currentEmote]
			if not list then
				return
			end
			local randomAssetId = getRandomAssetId(list) -- inferred equivalent call
			self.props.playEmote(currentEmote, segment, randomAssetId)
		end,

		[Roact.Event.MouseLeave] = function()
			self.props.focusSegment(0)
		end,
	}, children)
end

local function mapStateToProps(data)
	return {
		displayOptions = data.displayOptions,
		emotesPage = data.emotesPage,
		emotesWheel = data.emotesWheel,
	}
end

local function mapDispatchToProps(callback)
	return {
		playEmote = function(currentEmote, segment, randomAssetId)
			return callback(PlayEmote(currentEmote, segment, randomAssetId))
		end,

		focusSegment = function(p)
			return callback(FocusSegment(p))
		end,

		hideMenu = function()
			return callback(HideMenu())
		end,
	}
end

return RoactRodux.connect(mapStateToProps, mapDispatchToProps)(EmotesButtons)