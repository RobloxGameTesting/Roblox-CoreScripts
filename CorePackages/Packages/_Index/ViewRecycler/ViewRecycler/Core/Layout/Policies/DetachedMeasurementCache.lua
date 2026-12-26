local DetachedMeasurementCache = {}

local function resolveCapacity(value: number?): number? -- 1 equivalent call inferred from this helper
	if value == nil then
		return 256
	end
	if value == math.huge then
		return nil
	end
	assert(
		type(value) == "number" and value >= 0 and value < math.huge and value % 1 == 0,
		"Layout.measured: detachedMeasurementCapacity must be zero, a positive integer, or math.huge"
	)

	return value
end

function DetachedMeasurementCache.new(value: number?)
	local capacity = resolveCapacity(value) -- inferred equivalent call
	local nexts = {}
	local nextNode
	local previous
	local count = 0

	local function unlink(nextNode2) -- 3 equivalent calls inferred from this helper
		if nextNode2.previous ~= nil then
			nextNode2.previous.next = nextNode2.next
		else
			nextNode = nextNode2.next
		end
		if nextNode2.next ~= nil then
			nextNode2.next.previous = nextNode2.previous
		else
			previous = nextNode2.previous
		end
		nextNode2.previous = nil
		nextNode2.next = nil
	end

	local function append(nextNode2) -- 2 equivalent calls inferred from this helper
		nextNode2.previous = previous
		if previous ~= nil then
			previous.next = nextNode2
		else
			nextNode = nextNode2
		end
		previous = nextNode2
	end

	local function take(key: string)
		local nextNode = nexts[key]
		if nextNode == nil then
			return nil
		end
		unlink(nextNode) -- inferred equivalent call
		nexts[key] = nil
		count -= 1
		return nextNode.value
	end

	local function put(key: string, value: number)
		if capacity == 0 then
			return
		end

		local nextNode2 = nexts[key]
		if nextNode2 ~= nil then
			nextNode2.value = value
			unlink(nextNode2) -- inferred equivalent call
			append(nextNode2) -- inferred equivalent call
			return
		end

		local nextNode3 = {
			key = key,
			value = value,
			previous = nil,
			next = nil,
		}
		nexts[key] = nextNode3
		append(nextNode3) -- inferred equivalent call
		count += 1

		if capacity ~= nil and count > capacity then
			local currentNext = nextNode
			unlink(currentNext) -- inferred equivalent call
			nexts[currentNext.key] = nil
			count -= 1
		end
	end

	return {
		put = put,
		take = take,
	}
end

return DetachedMeasurementCache