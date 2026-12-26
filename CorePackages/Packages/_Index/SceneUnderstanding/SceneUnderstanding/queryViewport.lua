local SceneUnderstanding = script:FindFirstAncestor("SceneUnderstanding")

local ViewportQueryOptions = require(SceneUnderstanding.options.ViewportQueryOptions)

local function queryViewport(camera, callback, p)
	local viewportQueryOptions = ViewportQueryOptions.new(p)

	local sum = 0
	local v = 1
	local sum2 = 0
	local v2 = 0

	local count = 1
	local count2 = 0
	local maxScreenDivisions = viewportQueryOptions.maxScreenDivisions

	local v3 = math.ceil(maxScreenDivisions / 2) - 1

	local viewport = {}
	for _ = 1, maxScreenDivisions * maxScreenDivisions do
		local vector2 = Vector2.new(
			(sum + 0.5 + v3) * (camera.ViewportSize.X / maxScreenDivisions),
			(sum2 + 0.5 + v3) * (camera.ViewportSize.Y / maxScreenDivisions)
		)
		local ray = camera:ScreenPointToRay(vector2.X, vector2.Y)

		local raycastResult = workspace:Raycast(
			ray.Origin,
			ray.Direction * viewportQueryOptions.maxDistance,
			viewportQueryOptions.raycastParams
		)

		if
			raycastResult
			and raycastResult.Instance
			and not table.find(viewport, raycastResult.Instance)
			and callback(raycastResult.Instance)
		then
			table.insert(viewport, raycastResult.Instance)

			if #viewport >= viewportQueryOptions.limit then
				break
			end
		end

		sum += v
		sum2 += v2
		count2 += 1

		if count2 == count then
			count2 = 0

			v2, v = v, -v2

			if v2 == 0 then
				count += 1
			end
		end
	end

	return viewport
end

return queryViewport