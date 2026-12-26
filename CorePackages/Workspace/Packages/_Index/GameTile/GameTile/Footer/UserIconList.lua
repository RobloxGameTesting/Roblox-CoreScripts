local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local Roact = require(parent.Roact)
local UIBlox = require(parent.UIBlox)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local GetImageData = require(parent.RobloxAppAssets).GetImageData
local FriendIcon = require(GameTile.Footer.FriendIcon)

local SourceSans = Enum.Font.SourceSans
local color = Color3.fromRGB(117, 117, 117)

local function NumberedIcon(props)
	local size = props.size
	local layoutOrder = props.layoutOrder
	local count = props.count

	return Roact.createElement(ImageSetLabel, {
		Size = UDim2.new(0, size, 0, size),
		LayoutOrder = layoutOrder,
		Image = GetImageData("LuaApp/graphic/gr-counter-slot-32x32") or "LuaApp/graphic/gr-counter-slot-32x32",
		BackgroundTransparency = 1,
	}, {
		Count = Roact.createElement("TextLabel", {
			Size = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Font = SourceSans,
			TextSize = 15,
			Text = "+" .. count,
			TextColor3 = color,
			BackgroundTransparency = 1,
		}),
	})
end

local UserIconList = Roact.PureComponent:extend("UserIconList")

UserIconList.defaultProps = { users = {} }

function UserIconList:render()
	local width = self.props.width
	local height = self.props.height
	local layoutOrder = self.props.layoutOrder
	local users = self.props.users
	local len = #users
	local count = 0
	local maskColor = self.props.maskColor

	if len <= 0 then
		return nil
	end

	local function GetMaxNumberOfIconsInWidth(height, width): number -- 2 equivalent calls inferred from this helper
		return math.floor((width + 3) / (height + 3))
	end

	local height2
	if height >= 32 and GetMaxNumberOfIconsInWidth(32, width) >= 3 then -- inferred equivalent call
		height2 = 32
	elseif height >= 24 then
		height2 = 24
	else
		height2 = height
	end

	local children = {}
	local maxNumberOfIconsInWidth = GetMaxNumberOfIconsInWidth(height2, width) -- inferred equivalent call
	if maxNumberOfIconsInWidth > 0 then
		if maxNumberOfIconsInWidth < len then
			count = len - (maxNumberOfIconsInWidth - 1)
		end

		children.ListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 3),
		})

		local count2 = count > 0 and maxNumberOfIconsInWidth - 1 or math.min(maxNumberOfIconsInWidth, len)
		for i = 1, count2 do
			local user = users[i]
			children["UserIcon" .. i] = Roact.createElement(FriendIcon, {
				user = user,
				itemSize = height2,
				layoutOrder = i,
				maskColor = maskColor,
			})
		end

		children.NumberedIcon = count > 0 and Roact.createElement(NumberedIcon, {
			size = height2,
			layoutOrder = maxNumberOfIconsInWidth,
			count = count,
		})
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(0, width, 0, height),
		LayoutOrder = layoutOrder,
		BackgroundTransparency = 1,
	}, children)
end

return UserIconList