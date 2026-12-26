local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local MomentsCommon = require(parent.MomentsCommon)

local function swipeLatencyMachine(data)
	local now = data.now
	local v

	local count = 0

	local function tryComplete() -- 2 equivalent calls inferred from this helper
		local v2 = v
		if v2 == nil then
			return
		end
		local settledAt, frameAt = v2.settledAt, v2.frameAt
		if settledAt == nil or frameAt == nil then
			return
		end

		v = nil
		data.onMeasurement(
			math.round(math.max(0, frameAt - settledAt)),
			math.round(math.max(frameAt, settledAt) - v2.committedAt),
			v2.dimensions
		)
	end

	local schedule = data.schedule or task.delay

	local function armCap(count2: number) -- 1 equivalent call inferred from this helper
		if data.capMs <= 0 then
			return
		end
		schedule(data.capMs / 1000, function()
			if count2 ~= count then
				return
			end

			v = nil
		end)
	end

	local function start(flag: boolean, flag2: boolean, dimensions)
		count += 1
		local committedAt = now()
		v = {
			committedAt = committedAt,
			settledAt = if flag then committedAt else nil,

			frameAt = if flag2 then committedAt else nil,
			dimensions = dimensions,
		}
		armCap(count) -- inferred equivalent call
		tryComplete() -- inferred equivalent call
	end

	local function update(a: boolean, b: boolean)
		local v2 = v
		if v2 == nil then
			return
		end
		if v2.settledAt == nil and a then
			v2.settledAt = now()
		end
		if v2.frameAt == nil and b then
			v2.frameAt = now()
		end
		tryComplete() -- inferred equivalent call
	end

	return {
		start = start,
		update = update,
	}
end

return swipeLatencyMachine