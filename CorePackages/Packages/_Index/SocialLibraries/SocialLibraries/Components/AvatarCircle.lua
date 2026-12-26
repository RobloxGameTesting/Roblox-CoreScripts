local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)

local Roact = dependencies.Roact
local imageSetLabel = dependencies.UIBlox.Core.ImageSet.ImageSetLabel

local AvatarCircle = Roact.PureComponent:extend("AvatarCircle")

AvatarCircle.PresetSize = {
	Size36x36 = "Size36x36",
	Size48x48 = "Size48x48",
}

local images = {
	[AvatarCircle.PresetSize.Size36x36] = "rbxasset://textures/ui/LuaChat/graphic/gr-profile-border-36x36.png",
	[AvatarCircle.PresetSize.Size48x48] = "rbxasset://textures/ui/LuaChat/graphic/gr-profile-border-48x48.png",
}

AvatarCircle.defaultProps = {
	thumbnails = {},
	onActivated = nil,

	circleColor3 = Color3.new(0.9, 0.9, 0.9),
	circleTransparency = 0,
	circleInteriorBackgroundColor3 = Color3.new(0.8, 0.8, 0.8),
	circleInteriorBackgroundTransparency = 0,
	circleDividerColor3 = Color3.new(0.7, 0.7, 0.7),
	circleDividerTransparency = 0,

	overlaySize = AvatarCircle.PresetSize.Size48x48,
	presenceImage = nil,
	presenceIndicatorSize = 14,
}

local function createAlignedContainerElement(horizontalAlignment)
	return {
		layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = horizontalAlignment,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}
end

function AvatarCircle:generateThumbnails(thumbnails)
	local len = #thumbnails
	local halfLen = len / 2
	local halfLen2 = len % 2 == 0 and halfLen or math.floor(halfLen)
	local difference = len - halfLen2

	local presenceIndicator

	if len == 1 then
		if self.props.showNewPresenceImage then
			presenceIndicator = Roact.createElement(imageSetLabel, {
				Size = UDim2.new(0, self.props.presenceIndicatorSize, 0, self.props.presenceIndicatorSize),
				BackgroundTransparency = 1,
				Image = self.props.presenceImage,
				ImageColor3 = self.props.presenceImageColor3,
				ImageTransparency = self.props.presenceImageTransparency,
			})
		else
			presenceIndicator = Roact.createElement("ImageLabel", {
				Size = UDim2.new(0, self.props.presenceIndicatorSize, 0, self.props.presenceIndicatorSize),
				BackgroundTransparency = 1,
				Image = self.props.presenceImage,
			})
		end
	end

	local alignedContainerElement = createAlignedContainerElement(Enum.HorizontalAlignment.Right)
	local alignedContainerElement2 = createAlignedContainerElement(Enum.HorizontalAlignment.Left)
	local alignedContainerElement3 = createAlignedContainerElement(Enum.HorizontalAlignment.Center)

	for i, image in ipairs(thumbnails) do
		local udim
		local xScale = 0
		local v
		local borderObject

		if len == 1 then
			udim = UDim2.new(1, 0, 1, 0)
			v = alignedContainerElement3
		elseif i <= halfLen2 then
			udim = UDim2.new(1 / halfLen2, 0, 1 / halfLen2, 0)
			v = alignedContainerElement

			if len == 3 or len == 2 then
				xScale = 0.125
			end

			borderObject = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				ZIndex = 2,
			}, {
				border = Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 2),
					Position = UDim2.new(0, 0, 1, -1),
					BorderSizePixel = 0,
					BackgroundColor3 = self.props.circleDividerColor3,
					BackgroundTransparency = self.props.circleDividerTransparency,
				}),

				borderVertical = Roact.createElement("Frame", {
					Size = UDim2.new(0, 2, 1, 0),
					Position = UDim2.new(0, -1, 0, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = self.props.circleDividerColor3,
					BackgroundTransparency = self.props.circleDividerTransparency,
				}),
			})
		else
			udim = UDim2.new(1 / difference, 0, 1 / difference, 0)
			v = alignedContainerElement2

			if len == 2 then
				xScale = -0.125
			end

			borderObject = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				ZIndex = 2,
			}, {
				border = Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 2),
					Position = UDim2.new(0, 0, 0, -1),
					BorderSizePixel = 0,
					BackgroundColor3 = self.props.circleDividerColor3,
					BackgroundTransparency = self.props.circleDividerTransparency,
				}),

				borderVertical = Roact.createElement("Frame", {
					Size = UDim2.new(0, 2, 1, 0),
					Position = UDim2.new(0, -1, 0, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = self.props.circleDividerColor3,
					BackgroundTransparency = self.props.circleDividerTransparency,
				}),
			})
		end

		v["thumbnail-" .. tostring(i + 1)] = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = udim,
			ClipsDescendants = true,
			LayoutOrder = #v + 1,
		}, {
			headshotContainer = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(xScale, 0, 0, 0),
				BackgroundTransparency = 1,
			}, {
				headshot = Roact.createElement("ImageLabel", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					Image = image,
				}),
			}),

			borderObject = borderObject,
		})
	end

	return {
		rightElements = alignedContainerElement2,
		leftElements = alignedContainerElement,
		centerElements = alignedContainerElement3,
		presenceIndicator = presenceIndicator,
	}
end

function AvatarCircle:render()
	local thumbnails = self.props.thumbnails
	local image = images[self.props.overlaySize]

	local thumbnails2 = self:generateThumbnails(thumbnails)

	return Roact.createElement("ImageButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = self.props.circleInteriorBackgroundColor3,
		BackgroundTransparency = self.props.circleInteriorBackgroundTransparency,
		BorderSizePixel = 0,
		Image = "",
		AutoButtonColor = false,
		ClipsDescendants = true,

		[Roact.Event.Activated] = self.props.onActivated,
	}, {
		imageMask = Roact.createElement("ImageLabel", {
			Image = image,
			ImageColor3 = self.props.circleColor3,
			ImageTransparency = self.props.circleTransparency,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			presenceFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
			}, {
				layout = Roact.createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Bottom,
				}),

				presenceIndicator = thumbnails2.presenceIndicator,
			}),
		}),

		center = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			elementContainer = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, thumbnails2.centerElements),
		}),

		left = Roact.createElement("Frame", {
			Size = UDim2.new(1, -1, 1, 0),
			Position = UDim2.new(-0.5, 0, 0, 0),
			BackgroundTransparency = 1,
		}, {
			elementContainer = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, thumbnails2.leftElements),
		}),

		right = Roact.createElement("Frame", {
			Size = UDim2.new(1, -1, 1, 0),
			Position = UDim2.new(0.5, -2, 0, 0),
			BackgroundTransparency = 1,
		}, {
			elementContainer = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, thumbnails2.rightElements),
		}),
	})
end

return AvatarCircle