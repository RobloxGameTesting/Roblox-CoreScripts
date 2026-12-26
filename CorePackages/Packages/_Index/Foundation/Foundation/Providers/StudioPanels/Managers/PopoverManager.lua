local HttpService = game:GetService("HttpService")

local Foundation = script:FindFirstAncestor("Foundation")
local Flags = require(Foundation.Utility.Flags)
local StudioUri = require(Foundation.Utility.Plugin.StudioUri)
local Types = require(script.Parent.Parent.Types)

local function bindToClose(pluginGui, fn) -- 1 equivalent call inferred from this helper
	if pluginGui:IsA("PluginGui") then
		pluginGui:BindToClose(fn)
	end
end

local function isStrictDescendantOf(active, p, p2): boolean -- 1 equivalent call inferred from this helper
	local parentPopoverId = p2.parentPopoverId
	while parentPopoverId do
		if parentPopoverId == p.id then
			return true
		end
		local entry = active[parentPopoverId]
		if not entry then
			break
		end
		parentPopoverId = entry.parentPopoverId
	end
	return false
end

local PopoverManager = {}
PopoverManager.__index = PopoverManager

function PopoverManager.new(Plugin, uriScope: string?)
	local self = setmetatable({}, PopoverManager)
	self._uriScope = uriScope

	self._plugin = Plugin
	self._panels = Plugin:GetPluginComponent("Panels")
	self._pluginUri = StudioUri.wrap(Plugin:GetUri())

	self._active = {}
	self._pool = {}
	self._didPrewarm = false
	if Flags.FoundationPopoverPluginPoolReclaim then
		self._destroyed = false
	end

	return self
end

function PopoverManager:openAtAsync(
	data,
	onClose,
	p: number?,
	parentPopoverId: string?,
	flag: boolean?,
	vector2: Vector2?
)
	local depth = if p == nil then 0 else p
	local panelAsync = self:_acquirePanelAsync(onClose, depth, parentPopoverId, flag == true)

	panelAsync.panel.Enabled = false

	self._panels:SetAttachmentAsync(panelAsync.uri, {
		TargetWidgetUri = data.targetWidgetUri,
		TargetAnchorPoint = data.targetAnchorPoint,
		SubjectAnchorPoint = data.subjectAnchorPoint,
		Offset = data.offset,
	})
	local vector2_2
	if Flags.FoundationPopoverPluginPoolReclaim then
		local vector = vector2 or Vector2.new(0, 0)

		vector2_2 = Vector2.new(math.ceil(math.min(3000, vector.X)), math.ceil(math.min(3000, vector.Y)))
		self._panels:SetSizeAsync(panelAsync.uri, vector2_2)
	else
		self._panels:SetSizeAsync(panelAsync.uri, Vector2.new(0, 0))
	end

	panelAsync.panel.Enabled = true
	panelAsync.open = true
	if Flags.FoundationPopoverPluginPoolReclaim then
		panelAsync.openingThread = nil
	end

	if Flags.FoundationPopoverPluginPoolReclaim then
		local generation = panelAsync.generation
		local clone = table.clone(data)
		local currentVector2 = vector2_2
		local count = 0
		local count2 = 0
		return {
			container = panelAsync.panel,
			popoverId = panelAsync.id,
			setSizeAsync = function(sizeAsync: Vector2)
				if panelAsync.generation ~= generation or not panelAsync.open then
					return
				end

				local vector2 = Vector2.new(
					math.ceil(math.min(3000, sizeAsync.X)),
					math.ceil(math.min(3000, sizeAsync.Y))
				)
				if currentVector2 == vector2 then
					return
				end

				currentVector2 = nil
				count2 += 1
				local thisCount = count2
				self._panels:SetSizeAsync(panelAsync.uri, vector2)
				if count2 == thisCount then
					currentVector2 = vector2
				end
			end,
			updateAsync = function(data)
				if panelAsync.generation ~= generation or not panelAsync.open then
					return
				end

				if
					clone
					and StudioUri.equals(clone.targetWidgetUri, data.targetWidgetUri)
					and clone.targetAnchorPoint == data.targetAnchorPoint
					and clone.subjectAnchorPoint == data.subjectAnchorPoint
					and clone.offset == data.offset
				then
					return
				end
				local clone2 = table.clone(data)
				clone = nil
				count += 1
				local thisCount = count
				self._panels:SetAttachmentAsync(panelAsync.uri, {
					TargetWidgetUri = clone2.targetWidgetUri,
					TargetAnchorPoint = clone2.targetAnchorPoint,
					SubjectAnchorPoint = clone2.subjectAnchorPoint,
					Offset = clone2.offset,
				})
				if count == thisCount then
					clone = clone2
				end
			end,
			close = function()
				self:_closePopover(panelAsync, true, generation)
			end,
		}
	end
	local generation = panelAsync.generation
	return {
		container = panelAsync.panel,
		popoverId = panelAsync.id,
		setSizeAsync = function(sizeAsync: Vector2)
			if panelAsync.generation ~= generation or not panelAsync.open then
				return
			end
			local x = math.ceil(math.min(3000, sizeAsync.X))
			local y = math.ceil(math.min(3000, sizeAsync.Y))
			self._panels:SetSizeAsync(panelAsync.uri, Vector2.new(x, y))
		end,
		updateAsync = function(data)
			if panelAsync.generation ~= generation or not panelAsync.open or not panelAsync.uri then
				return
			end

			self._panels:SetAttachmentAsync(panelAsync.uri, {
				TargetWidgetUri = data.targetWidgetUri,
				TargetAnchorPoint = data.targetAnchorPoint,
				SubjectAnchorPoint = data.subjectAnchorPoint,
				Offset = data.offset,
			})
		end,
		close = function()
			self:_closePopover(panelAsync, true, generation)
		end,
	}
end

function PopoverManager:_createPanelAsync(id: string, depth: number, focusable: boolean)
	local qWidgetPluginGui = self._plugin:CreateQWidgetPluginGui(id, {
		Id = id,
		InitialEnabled = not Flags.FoundationPopoverPluginPoolReclaim,
		Tooltip = true,
		Focusable = focusable,
		Transparent = true,
		Resizable = true,
		Title = id,
		ZIndex = depth + 200,
	})
	qWidgetPluginGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	return qWidgetPluginGui, StudioUri.join(self._pluginUri, {
		Category = "Panels",
		ItemId = id,
	})
end

function PopoverManager:_makePopoverId(): string
	local text = if self._uriScope then `/{self._uriScope}` else ""
	return `Popovers{text}/{HttpService:GenerateGUID(false)}`
end

function PopoverManager:_createPopoverAsync(id: string, depth: number, isFocusable: boolean)
	local pluginGui, uri = self:_createPanelAsync(id, depth, isFocusable)
	if Flags.FoundationPopoverPluginPoolReclaim and self._destroyed then
		pluginGui:Destroy()
		error("PopoverManager is destroyed")
	end

	local popoverAsync = {
		id = id,
		uri = uri,
		panel = pluginGui,
		open = false,
		depth = depth,
		isFocusable = isFocusable,
		generation = 0,
		parentPopoverId = nil,
		onClose = nil,
	}

	bindToClose(pluginGui, function() -- inferred equivalent call
		self:_closePopover(popoverAsync, false, popoverAsync.generation)
	end)

	if pluginGui:IsA("PluginGui") then
		pluginGui.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 and popoverAsync.open then
				self:_closeChildPopovers(popoverAsync)
			end
		end)
	end

	return popoverAsync
end

function PopoverManager:_createTrackedPopoverAsync(popoverId: string, p: number, flag: boolean)
	local thread = coroutine.running()
	local flag2 = false
	local flag3 = false
	local success = false
	local result

	task.spawn(function()
		success, result = pcall(self._createPopoverAsync, self, popoverId, p, flag)
		flag2 = true
		if success then
			local result2 = result
			result2.openingThread = thread
			self._active[popoverId] = result2
			if coroutine.status(thread) == "dead" then
				self:_closePopover(result2, true, result2.generation)
			end
		end
		if flag3 and coroutine.status(thread) == "suspended" then
			task.spawn(thread)
		end
	end)
	if not flag2 then
		flag3 = true
		coroutine.yield()
	end
	if not success then
		error(result)
	end
	self._active[popoverId] = nil
	result.openingThread = nil
	return result
end

function PopoverManager:_activatePopover(state, onClose, parentPopoverId: string?)
	state.generation += 1
	state.onClose = onClose
	state.parentPopoverId = parentPopoverId
	state.open = false
	if Flags.FoundationPopoverPluginPoolReclaim then
		state.openingThread = coroutine.running()
	end
	self._active[state.id] = state
end

function PopoverManager:_reclaimAbandonedPopovers()
	local list = {}
	for _, v in self._active do
		local openingThread = v.openingThread
		if openingThread and coroutine.status(openingThread) == "dead" then
			table.insert(list, v)
		end
	end
	for _, state in list do
		self:_closePopover(state, true, state.generation)
	end
end

function PopoverManager:_tryAcquireFromPool(onClose, depth: number, parentPopoverId: string?, isFocusable: boolean)
	local list = self._pool[depth]
	local state
	if list then
		for i = #list, 1, -1 do
			local item = list[i]
			if item.isFocusable == isFocusable then
				state = table.remove(list, i)
				break
			end
		end
	end
	if not state then
		return nil
	end

	self:_activatePopover(state, onClose, parentPopoverId)
	return state
end

function PopoverManager:_acquirePanelAsync(onClose, depth: number, parentPopoverId: string?, isFocusable: boolean)
	if Flags.FoundationPopoverPluginPoolReclaim then
		if self._destroyed then
			error("PopoverManager is destroyed")
		end
		self:_reclaimAbandonedPopovers()
	end

	local state = self:_tryAcquireFromPool(onClose, depth, parentPopoverId, isFocusable)
	if state then
		return state
	end

	local popoverId = self:_makePopoverId()
	local popoverAsync
	if Flags.FoundationPopoverPluginPoolReclaim then
		popoverAsync = self:_createTrackedPopoverAsync(popoverId, depth, isFocusable)
	else
		popoverAsync = self:_createPopoverAsync(popoverId, depth, isFocusable)
	end
	self:_activatePopover(popoverAsync, onClose, parentPopoverId)
	return popoverAsync
end

function PopoverManager:prewarmPoolAsync(p: number)
	if Flags.FoundationPopoverPluginPoolReclaim and self._destroyed then
		return
	end

	if self._didPrewarm then
		return
	end

	local limit = math.max(0, p)
	for i = 0, limit do
		if self._pool[i] == nil then
			self._pool[i] = {}
		end

		local list = self._pool[i]
		if #list == 0 then
			local popoverAsync
			if Flags.FoundationPopoverPluginPoolReclaim then
				popoverAsync = self:_createTrackedPopoverAsync(self:_makePopoverId(), i, false)
			else
				popoverAsync = self:_createPopoverAsync(self:_makePopoverId(), i, false)
			end
			popoverAsync.panel.Enabled = false
			table.insert(list, popoverAsync)
		end
	end

	self._didPrewarm = true
end

function PopoverManager:_closeChildPopovers(popoverAsync)
	local list = {}
	for _, v in self._active do
		if v.open and v.id ~= popoverAsync.id and isStrictDescendantOf(self._active, popoverAsync, v) then -- inferred equivalent call
			table.insert(list, v)
		end
	end

	for _, state in list do
		self:_closePopover(state)
	end
end

function PopoverManager:_closePopover(state, flag: boolean?, generation: number?)
	if generation ~= nil and state.generation ~= generation then
		return
	end
	if Flags.FoundationPopoverPluginPoolReclaim then
		if self._active[state.id] ~= state then
			return
		end
		local openingThread = state.openingThread
		if openingThread then
			if coroutine.status(openingThread) == "suspended" then
				task.cancel(openingThread)
			end
			state.openingThread = nil
		end
		state.open = false
		state.panel.Enabled = false
		self._active[state.id] = nil
		local onClose = state.onClose
		state.onClose = nil
		local depth = state.depth
		if not self._pool[depth] then
			self._pool[depth] = {}
		end
		table.insert(self._pool[depth], state)
		if not flag and onClose then
			onClose()
		end
		return
	end
	if not state.open then
		return
	end

	state.open = false
	state.panel.Enabled = false

	if not flag and state.onClose then
		state.onClose()
	end

	self._active[state.id] = nil

	local depth = state.depth
	if not self._pool[depth] then
		self._pool[depth] = {}
	end
	table.insert(self._pool[depth], state)
end

function PopoverManager:closeAll()
	local list = {}
	for _, v in self._active do
		table.insert(list, v)
	end
	for _, state in list do
		self:_closePopover(state)
	end
end

function PopoverManager:destroy()
	if Flags.FoundationPopoverPluginPoolReclaim then
		self._destroyed = true
		self:_reclaimAbandonedPopovers()
	end
	self:closeAll()

	for _, v in self._pool do
		for _, v2 in v do
			if v2.panel then
				v2.panel:Destroy()
			end
		end
	end
	self._pool = {}
end

return PopoverManager