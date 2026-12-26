local RunService = game:GetService("RunService")
local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Image = Foundation.Image
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius

local ItemCardThumbnailSkeleton = require(script.Parent.ItemCardThumbnailSkeleton)

local useDesignTokens = require(parent.Style).useDesignTokens

local FFlagLuaAppHomePageFirstImageLoadObserver = require(parent.SharedFlags).FFlagLuaAppHomePageFirstImageLoadObserver

local FFlagAXTestSkeletonInCatalog = require(parent.AvatarExperienceFlags).FFlagAXTestSkeletonInCatalog
local v = game:DefineFastFlag("AXTestDontUseSkeletonOnloadInCatalog", false) and FFlagAXTestSkeletonInCatalog

local function ItemCardThumbnail(props, callback)
	local state, setState = React.useState(false)
	local designTokens = useDesignTokens()
	local tag = props.tag

	local tag2
	if FFlagLuaAppHomePageFirstImageLoadObserver then
		tag2 = if tag then `{tag} observed-image` else "observed-image"
	else
		tag2 = tag
	end

	local ref = React.useCallback(
		function(current)
			if typeof(callback) == "function" then
				callback(current)
			elseif typeof(callback) == "table" then
				callback.current = current
			end
			setState(false)
			if current and props.url then
				local heartbeatConnection
				local now = tick()
				heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
					now += dt
					if current.IsLoaded then
						setState(true)
						if props.onLoaded then
							props.onLoaded(now)
						end
						heartbeatConnection:Disconnect()
					elseif not current.Parent then
						heartbeatConnection:Disconnect()
					end
				end)
			end
		end,
		{
			props.onLoaded,
			props.url,
		}
	)
	if FFlagAXTestSkeletonInCatalog and props.inSkeletonExperiment then
		return React.createElement(React.Fragment, nil, {
			ItemCardThumbnailSkeleton = if not v and not state
				then React.createElement(ItemCardThumbnailSkeleton, {
					Size = UDim2.fromScale(1, 1),
					ZIndex = 2,
					testId = `item-card-thumbnail-skeleton-{props.url}`,
					radius = Radius.Medium,
				})
				else nil,

			ItemCardThumbnailImage = React.createElement(Image, {
				imageRect = props.imageRect,
				Image = props.url,
				Size = UDim2.fromScale(1, 1),
				ScaleType = Enum.ScaleType.Crop,
				ref = ref,
				testId = `item-card-thumbnail-image-{props.url}`,
				tag = props.tag,
			}, {
				CornerRadius = React.createElement("UICorner", {
					CornerRadius = UDim.new(0, designTokens.Radius.Medium),
				}),
			}),
		})
	end

	return React.createElement(React.Fragment, nil, {
		ItemCardThumbnailSkeleton = if not state
			then React.createElement(Skeleton, {
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
				testId = `item-card-thumbnail-skeleton-{props.url}`,
				radius = Radius.Medium,
			})
			else nil,

		ItemCardThumbnailImage = React.createElement(Image, {
			imageRect = props.imageRect,
			Image = props.url,
			Size = UDim2.fromScale(1, 1),
			ScaleType = Enum.ScaleType.Crop,
			ref = ref,
			testId = `item-card-thumbnail-image-{props.url}`,
			tag = tag2,
		}, {
			CornerRadius = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, designTokens.Radius.Medium),
			}),
		}),
	})
end

return React.forwardRef(ItemCardThumbnail)