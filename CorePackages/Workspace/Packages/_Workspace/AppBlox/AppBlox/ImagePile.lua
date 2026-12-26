local AppBlox = script:FindFirstAncestor("AppBlox")

local parent = AppBlox.Parent

local Cryo = require(parent.Cryo)
local Logger = require(parent.Loggers).Logger
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)

local Core = UIBlox.Core
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local useStyle = Core.Style.useStyle

local result = Logger:new(script.Name)

local function ImagePile(p)
	local style = useStyle()
	local tokens = style.Tokens

	local result2 = React.useMemo(function()
		return {
			imageBorderColor = tokens.Color.Extended.White.White_100.Color3,
			imageBorderThickness = tokens.Size.Size_50,
		}
	end, { tokens })
	local union = Cryo.Dictionary.union(result2, p)

	local result3 = React.useMemo(function()
		return {
			[1] = {
				Attribute1 = {
					AnchorPoint = Vector2.new(0, 0),
					Position = UDim2.fromScale(0, 0),
					Size = UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_1000),
					ZIndex = 1,
				},
			},
			[2] = {
				Attribute1 = {
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.fromScale(0, 1),
					Size = UDim2.fromOffset(tokens.Size.Size_700, tokens.Size.Size_700),
					ZIndex = 2,
				},
				Attribute2 = {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromScale(1, 0),
					Size = UDim2.fromOffset(tokens.Size.Size_700, tokens.Size.Size_700),
					ZIndex = 1,
				},
			},
		}
	end, { tokens })

	local callback = React.useCallback(function(p: number, p2: number)
		local index = math.min(p, 2)
		return result3[index]["Attribute" .. p2]
	end, { result3 })

	local children = React.useMemo(function()
		local children = {}

		for i, props in union.images do
			if i > 2 then
				result:warning("More than 2 images provided but only the first 2 will be shown.")
				break
			end

			local guiObject = callback(#union.images, i)
			props.AnchorPoint = guiObject.AnchorPoint
			props.Position = guiObject.Position
			props.Size = guiObject.Size
			props.ZIndex = guiObject.ZIndex

			local text = tostring(i)
			children[text] = React.createElement(ImageSetLabel, props, {
				UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				UIStroke = React.createElement("UIStroke", {
					Color = union.imageBorderColor,
					Thickness = union.imageBorderThickness,
					Transparency = 0,
				}),
			})
		end

		return children
	end, { union.images })

	if #union.images == 0 then
		result:warning("Cannot have empty list of images")
		return nil
	end
	return React.createElement("Frame", {
		[React.Tag] = "data-testid=ImagePile",
		BackgroundTransparency = 1,
		Name = "ImagePile",
		Size = UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_1000),
	}, children)
end

return ImagePile