local SponsoredAdViewability = script:FindFirstAncestor("SponsoredAdViewability")
local parent = SponsoredAdViewability.Parent

local React = require(parent.React)
local useViewportBounds = require(parent.ViewportUtils).useViewportBounds

local SponsoredAdViewabilityDetector = require(script.Parent.SponsoredAdViewabilityDetector)
local sponsoredAdViewabilityTelemetry = require(script.Parent.sponsoredAdViewabilityTelemetry)

local function useSponsoredAdViewabilityDetector(surfaceScope, current: string?, p)
	local viewportBounds = useViewportBounds()

	local ref = React.useRef(nil)
	if ref.current == nil then
		ref.current = SponsoredAdViewabilityDetector.new({
			onSessionStart = sponsoredAdViewabilityTelemetry.logSponsoredAdLoad,
			onMilestone = sponsoredAdViewabilityTelemetry.logSponsoredAdViewableImpression,
			onVideoProgress = sponsoredAdViewabilityTelemetry.logSponsoredAdVideoProgress,
			onUnload = sponsoredAdViewabilityTelemetry.logSponsoredAdUnload,
		})
	end

	React.useEffect(function()
		local current = ref.current
		if current ~= nil then
			current:setViewportBounds(viewportBounds)
		end
	end, { viewportBounds })

	React.useEffect(function()
		local current = ref.current
		if current == nil then
			return
		end

		current:setSurfaceScope(surfaceScope)
		if surfaceScope == nil then
			return
		end

		current:start()

		return function()
			current:reset()
		end
	end, { surfaceScope })

	React.useEffect(function()
		if p == nil then
			return
		end
		local current = ref.current
		if current == nil then
			return
		end

		local connections = {
			p.OnHide:Connect(function()
				current:pause()
			end),
			p.OnUnhide:Connect(function()
				current:resume()
			end),
		}
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { p })

	local ref2 = React.useRef(current)
	React.useEffect(function()
		local refCurrent = ref.current
		local current2 = ref2.current
		ref2.current = current
		if refCurrent ~= nil and current2 ~= nil and current2 ~= current then
			refCurrent:onFeedRefresh()
		end
	end, { current })
end

return useSponsoredAdViewabilityDetector