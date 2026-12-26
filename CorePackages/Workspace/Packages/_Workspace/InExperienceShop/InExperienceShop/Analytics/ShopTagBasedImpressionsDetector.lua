local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local CollectionService = game:GetService("CollectionService")
local React = require(parent.React)

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local UnifiedEventLogConstants = AvatarExperienceAnalytics.UnifiedEventLogConstants

local ShopScreenSizeImpressionsDetector = require(script.Parent.ShopScreenSizeImpressionsDetector)

local function ShopTagBasedImpressionsDetector(props)
	local ref = React.useRef({})
	local ref2 = React.useRef({})

	local filterImpressionFunc = React.useCallback(function(instance)
		return not ref.current[instance:GetFullName()]
	end, {})

	local onImpressionsDetected = React.useCallback(function(visibleInstances)
		local visibleInstancesByFullName = {}

		for _, visibleInstance in visibleInstances do
			local fullName = visibleInstance:GetFullName()

			if not ref.current[fullName] then
				visibleInstancesByFullName[fullName] = visibleInstance

				if not ref2.current[fullName] then
					ref2.current[fullName] = visibleInstance.AncestryChanged:Connect(function()
						if not visibleInstance.Parent then
							ref.current[fullName] = nil
							if ref2.current[fullName] then
								ref2.current[fullName]:Disconnect()
								ref2.current[fullName] = nil
							end
						end
					end)
				end

				ref.current[fullName] = true
			end
		end

		if next(visibleInstancesByFullName) and props.extensions then
			for _, visibleInstance in visibleInstancesByFullName do
				for _, extension in props.extensions do
					extension({ visibleInstance = visibleInstance })
				end
			end
		end
	end, { props.extensions })

	React.useEffect(function()
		return function()
			for _, connection in ref2.current do
				if connection then
					connection:Disconnect()
				end
			end
			ref2.current = {}
		end
	end, {})

	local collectObjectsFunc = React.useCallback(function()
		return CollectionService:GetTagged(UnifiedEventLogConstants.TAG_NAME)
	end, {})

	return React.createElement(ShopScreenSizeImpressionsDetector, {
		parentRef = props.parentRef,
		pageFilter = props.pageFilter,
		onRequestImpressionsSignal = props.requestImpressionsSignal,
		filterImpressionFunc = filterImpressionFunc,
		onImpressionsDetected = onImpressionsDetected,
		collectObjectsFunc = collectObjectsFunc,
	})
end

return ShopTagBasedImpressionsDetector