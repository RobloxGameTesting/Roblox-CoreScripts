local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local Foundation = require(CorePackages.Packages.Foundation)

local Image = Foundation.Image
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function ImagePreview(props)
	local tokens = useTokens()

	local result = React.useMemo(function()
		return {
			{ id = "Black", style = tokens.Color.Extended.Black.Black_100 },
			{ id = "White", style = tokens.Color.Extended.White.White_100 },
			{ id = "Checkerboard", style = tokens.Color.Extended.White.White_0, image = "rbxassetid://6372755229" },
		}
	end, { tokens })

	local state, setState = React.useState(1)

	local ref = React.useRef(false)
	local duration = if props.autoRotateSeconds then props.autoRotateSeconds / #result else 0

	React.useEffect(function()
		if duration <= 0 then
			return function() end
		end

		task.spawn(function()
			for _ = 2, #result do
				task.wait(duration)
				if ref.current then
					return
				end
				setState(function(x)
					return x % #result + 1
				end)
			end
		end)

		return function()
			ref.current = true
		end
	end, { duration, result })

	local backgroundStyle, setBackgroundStyle = React.useBinding(result[1].style)
	local time_300 = tokens.Time.Time_300

	React.useEffect(function()
		local value = backgroundStyle:getValue()
		local style = result[state].style
		local flag = false

		task.spawn(function()
			local elapsed = 0
			while elapsed < time_300 do
				elapsed += task.wait()
				if flag then
					return
				end
				local alpha = math.min(elapsed / time_300, 1)
				setBackgroundStyle({
					Color3 = value.Color3:Lerp(style.Color3, alpha),
					Transparency = value.Transparency + (style.Transparency - value.Transparency) * alpha,
				})
			end
		end)

		return function()
			flag = true
		end
	end, { state, result, time_300, backgroundStyle, setBackgroundStyle })

	local children = {}
	for layoutOrder, v in result do
		children[v.id] = React.createElement(View, {
			LayoutOrder = layoutOrder,
			tag = {
				["size-350 radius-small"] = true,
				["stroke-thick stroke-emphasis"] = layoutOrder == state,
				["stroke-standard stroke-default"] = layoutOrder ~= state,
			},
			backgroundStyle = v.style,
			onActivated = function()
				ref.current = true
				setState(layoutOrder)
			end,
			testId = `ImagePreviewBackgroundSwatch{v.id}`,
		}, {
			Checkerboard = v.image and React.createElement(Image, {
				tag = "size-full radius-small",
				Image = v.image,
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.fromOffset(tokens.Size.Size_150, tokens.Size.Size_150),
			}) or nil,
		})
	end

	return React.createElement(
		View,
		{ tag = "col align-x-center gap-xsmall size-full" },
		{
			Preview = React.createElement(Image, {
				LayoutOrder = 1,
				tag = "size-full aspect-1-1 radius-small clip",
				backgroundStyle = backgroundStyle,
				imageStyle = backgroundStyle:map(function(value)
					return {
						Color3 = tokens.Color.Extended.White.White_100.Color3,
						Transparency = 1 - value.Transparency,
					}
				end),
				Image = "rbxassetid://6372755229",
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.fromOffset(tokens.Size.Size_400, tokens.Size.Size_400),
				testId = "ImagePreviewBackground",
			}, {
				Asset = React.createElement(Image, {
					tag = "size-full",
					ImageContent = props.imageContent,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 2,
					testId = "ImagePreviewAsset",
				}),
			}),
			Swatches = React.createElement(
				View,
				{ tag = "row gap-xsmall auto-xy", LayoutOrder = 2, testId = "ImagePreviewSwatches" },
				children
			),
		}
	)
end

return ImagePreview