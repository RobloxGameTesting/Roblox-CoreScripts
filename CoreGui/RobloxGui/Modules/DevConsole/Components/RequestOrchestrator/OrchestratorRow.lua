local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Constants = require(script.Parent.Parent.Parent.Constants)
local Mono = Constants.Font.Mono

local v = {
	inflight = Color3.fromRGB(255, 165, 0),
	retrying = Color3.fromRGB(255, 165, 0),
	success = Color3.fromRGB(66, 135, 245),
	failure = Color3.fromRGB(220, 50, 50),
	exhausted = Color3.fromRGB(220, 50, 50),
	queueOp = Color3.fromRGB(0, 149, 235),
	queueRetry = Color3.fromRGB(239, 68, 68),
	batchOutline = Color3.fromRGB(255, 171, 37),
	labelText = Color3.fromRGB(200, 200, 200),
	queueText = Color3.fromRGB(160, 160, 160),

	cacheHot = Color3.fromRGB(100, 255, 180),
	cacheCold = Color3.fromRGB(60, 120, 95),
	cacheEmpty = Constants.Color.BaseGray,
	idleText = Color3.fromRGB(70, 70, 70),
	timelineTick = Color3.fromRGB(50, 50, 50),
	timelineBackground = Color3.fromRGB(20, 20, 20),
	rowBackground = Color3.fromRGB(28, 28, 28),
}

local function lerp(a, b, t) -- 2 equivalent calls inferred from this helper
	return a + (b - a) * t
end

local function smooth(clamped) -- 2 equivalent calls inferred from this helper
	return clamped * clamped * (3 - 2 * clamped)
end

local function renderTypeLabel(text)
	return Roact.createElement("TextLabel", {
		Size = UDim2.new(0, 130, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = v.labelText,
		TextSize = 12,
		Font = Mono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
end

local function resolveMaxSize(props) -- 1 equivalent call inferred from this helper
	local observedMaxBatchSize = props.observedMaxBatchSize
	if observedMaxBatchSize and observedMaxBatchSize > 0 then
		return observedMaxBatchSize
	end
	return nil
end

local function renderBatchOutline(props, maxSize)
	local clampedMaxSize = math.min(maxSize, 30)
	local panelWidth = props.panelWidth
	if panelWidth and panelWidth > 0 then
		local v2 = panelWidth - 374 - 8 - 8 + 3
		local rounded = math.floor(v2 / 19)
		clampedMaxSize = math.min(clampedMaxSize, rounded)
	end
	local clamped = math.max(1, clampedMaxSize)
	local flag = clamped < maxSize

	local xOffset = clamped * 16 + math.max(0, clamped - 1) * 3 + 8

	return Roact.createElement("Frame", {
		Size = UDim2.new(0, xOffset, 0, 21),
		Position = UDim2.new(0, 374, 0, 1.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, {
		Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		Stroke = Roact.createElement("UIStroke", {
			Color = v.batchOutline,
			Thickness = 1.5,
			Transparency = 0.15,
		}),
		Overflow = if flag
			then Roact.createElement("TextLabel", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -2, 0.5, 0),
				Size = UDim2.new(0, 10, 1, 0),
				BackgroundTransparency = 1,
				Text = "»",
				TextColor3 = v.batchOutline,
				TextSize = 12,
				Font = Mono,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextYAlignment = Enum.TextYAlignment.Center,
			})
			else nil,
	})
end

local function renderIdleQueue()
	return Roact.createElement("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "idle",
		TextColor3 = v.idleText,
		TextSize = 10,
		Font = Mono,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
end

local function renderCacheChildren(cache, now)
	local children = {}
	local items = if cache then cache.items else {}
	local len = #items

	children.Count = Roact.createElement("TextLabel", {
		Size = UDim2.new(1, 0, 0, 12),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Text = string.format("cache %d", len),
		TextColor3 = v.queueText,
		TextSize = 10,
		Font = Mono,
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	for i, item in ipairs(items) do
		if i > 48 then
			break
		end
		local remainder = (i - 1) % 12
		local rounded = math.floor((i - 1) / 12)
		local alpha = 0
		if item.lastHitTime then
			alpha = math.clamp(1 - (now - item.lastHitTime) / 0.6, 0, 1)
		end
		children["c" .. i] = Roact.createElement("Frame", {
			Position = UDim2.new(0, remainder * 10, 0, rounded * 10 + 12),
			Size = UDim2.new(0, 8, 0, 8),
			BackgroundColor3 = v.cacheCold:Lerp(v.cacheHot, alpha),
			BorderSizePixel = 0,
		}, {
			Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 2) }),
		})
	end

	for i = len + 1, 48 do
		local remainder = (i - 1) % 12
		local rounded = math.floor((i - 1) / 12)
		children["e" .. i] = Roact.createElement("Frame", {
			Position = UDim2.new(0, remainder * 10, 0, rounded * 10 + 12),
			Size = UDim2.new(0, 8, 0, 8),
			BackgroundColor3 = v.cacheEmpty,
			BorderSizePixel = 0,
		}, {
			Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 2) }),
		})
	end

	return children
end

local function renderTimelineChildren(batches, now)
	local elapsed = now - 30
	local children = {}

	for k, batch in pairs(batches) do
		local attempts = batch.attempts or {}
		local len = #attempts
		for i, attempt in ipairs(attempts) do
			local finish = attempt.finish or now

			if finish >= elapsed then
				local xScale = math.max(0, (attempt.start - elapsed) / 30)
				local clamped = math.min(1, (finish - elapsed) / 30)
				if xScale < clamped then
					local backgroundColor = if i == len then v[batch.state] or v.inflight else v.retrying

					children["batch_" .. k .. "_" .. i] = Roact.createElement("Frame", {
						Position = UDim2.new(xScale, 0, 0, 2),
						Size = UDim2.new(clamped - xScale, 0, 1, -4),
						BackgroundColor3 = backgroundColor,
						BorderSizePixel = 0,
					}, {
						Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
					})
				end
			end
		end
	end

	for i = 0, 2 do
		local xScale = 1 - i * 10 / 30
		children["tick_" .. i] = Roact.createElement("Frame", {
			Position = UDim2.new(xScale, 0, 0, 0),
			Size = UDim2.new(0, 1, 1, 0),
			BackgroundColor3 = v.timelineTick,
			BorderSizePixel = 0,
		})
	end

	return children
end

local OrchestratorRow = Roact.Component:extend("OrchestratorRow")

function OrchestratorRow:init()
	self.opAnim = {}
end

function OrchestratorRow:renderQueueChildren(queue, maxSize, start)
	local children = {}

	local list = {}
	for _, id in ipairs(queue.retryOps or {}) do
		table.insert(list, { id = id, isRetry = true })
	end
	for _, id in ipairs(queue.ops or {}) do
		table.insert(list, { id = id, isRetry = false })
	end

	local difference = start - queue.createdTime
	local len = #list

	children.Info = Roact.createElement("TextLabel", {
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(0, 120, 1, 0),
		BackgroundTransparency = 1,
		Text = if maxSize
			then string.format("%d/%d ops  %.1fs", len, maxSize, difference)
			else string.format("%d ops  %.1fs", len, difference),
		TextColor3 = v.queueText,
		TextSize = 10,
		Font = Mono,
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	local idSet = {}
	for i, item in ipairs(list) do
		if i > 30 then
			break
		end

		local id = item.id
		if idSet[id] then
			id ..= "#" .. i
		end
		idSet[id] = true

		local toX = 120 + (i - 1) * 19
		local v2 = self.opAnim[id]
		if not v2 then
			local fromX = if item.isRetry then toX - 19 else toX
			v2 = { fromX = fromX, toX = toX, start = start }
			self.opAnim[id] = v2
		elseif v2.toX ~= toX then
			v2.fromX = lerp(v2.fromX, v2.toX, smooth(math.clamp((start - v2.start) / 0.25, 0, 1))) -- inferred equivalent call
			v2.toX = toX
			v2.start = start
		end

		local xOffset = lerp(v2.fromX, v2.toX, smooth(math.clamp((start - v2.start) / 0.25, 0, 1))) -- inferred equivalent call

		local backgroundColor = v.queueOp
		local backgroundTransparency = 0
		if item.isRetry then
			backgroundColor = v.queueRetry
			backgroundTransparency = (math.sin(start * 7) * 0.5 + 0.5) * 0.75
		end

		children["op_" .. id] = Roact.createElement("Frame", {
			Position = UDim2.new(0, xOffset, 0.5, -8),
			Size = UDim2.new(0, 16, 0, 16),
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = backgroundTransparency,
			BorderSizePixel = 0,
		}, {
			Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 3) }),
		})
	end

	for k in pairs(self.opAnim) do
		if not idSet[k] then
			self.opAnim[k] = nil
		end
	end

	return children
end

function OrchestratorRow:render()
	local orchestratorType = self.props.orchestratorType
	local batches = self.props.batches
	local queue = self.props.queue
	local now = self.props.now
	local size = self.props.size
	local layoutOrder = self.props.layoutOrder

	local children = {}

	children.Label = renderTypeLabel(orchestratorType)

	children.CacheGrid = Roact.createElement("Frame", {
		Size = UDim2.new(0, 120, 1, 0),
		Position = UDim2.new(0, 134, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, renderCacheChildren(self.props.cache, now))

	local maxSize = resolveMaxSize(self.props) -- inferred equivalent call
	if maxSize then
		children.BatchOutline = renderBatchOutline(self.props, maxSize)
	end

	local children2

	if queue then
		children2 = self:renderQueueChildren(queue, maxSize, now)
	else
		self.opAnim = {}
		children2 = { Idle = renderIdleQueue() }
	end
	children.Queue = Roact.createElement("Frame", {
		Size = UDim2.new(1, -258, 0, 24),
		Position = UDim2.new(0, 258, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, children2)

	children.Timeline = Roact.createElement("Frame", {
		Size = UDim2.new(1, -258, 0, 28),
		Position = UDim2.new(0, 258, 0, 24),
		BackgroundColor3 = v.timelineBackground,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, renderTimelineChildren(batches, now))

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundColor3 = v.rowBackground,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder,
	}, children)
end

return OrchestratorRow