local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local observeGuiOnScreen = require(script.Parent.observeGuiOnScreen)

local cframe = CFrame.new(0, 2000, 0)

local function saveCamera(instance) -- 1 equivalent call inferred from this helper
	return {
		instance = instance,
		cframe = instance.CFrame,
		focus = instance.Focus,
		fieldOfView = instance.FieldOfView,
		fieldOfViewMode = instance.FieldOfViewMode,
		cameraType = instance.CameraType,
	}
end

local function guiToViewportY(y: number) -- 1 equivalent call inferred from this helper
	return y + GuiService:GetGuiInset().Y
end

local function getStudsPerPixel(camera, y: number) -- 2 equivalent calls inferred from this helper
	local distance = (camera.Focus.Position - camera.CFrame.Position).Magnitude
	return 2 * distance * math.tan(math.rad(camera.FieldOfView) / 2) / y
end

local function getCoverage(item): number -- 1 equivalent call inferred from this helper
	local y = item.pager.AbsolutePosition.Y
	local y2 = item.pager.AbsoluteSize.Y
	if y2 <= 0 then
		return 0
	end
	local y3 = item.page.AbsolutePosition.Y
	local difference = math.min(y3 + item.page.AbsoluteSize.Y, y + y2) - math.max(y3, y)
	return math.clamp(difference / y2, 0, 1)
end

local function createAvatarSceneStage()
	local list = {}
	local valuesByKey = {}
	local byPager = {}
	local count = 0
	local lastOwner
	local currentCamera
	local currentAvatarMomentCamera
	local result
	local cframe2
	local flag = false
	local renderSteppedConnection
	local connections = {}

	local function acquireCamera() -- 1 equivalent call inferred from this helper
		local currentCamera2 = Workspace.CurrentCamera
		if currentCamera2 == nil then
			local avatarMomentCamera = Instance.new("Camera")
			avatarMomentCamera.Name = "AvatarMomentCamera"
			avatarMomentCamera.Parent = Workspace
			Workspace.CurrentCamera = avatarMomentCamera
			currentAvatarMomentCamera = avatarMomentCamera
			currentCamera2 = avatarMomentCamera
		end

		currentCamera = currentCamera2
		result = saveCamera(currentCamera2) -- inferred equivalent call
		cframe2 = nil
	end

	local function releaseCamera()
		local v = result
		local previousCamera = currentCamera
		result = nil
		currentCamera = nil

		if
			v ~= nil
			and previousCamera ~= nil
			and v.instance.Parent ~= nil
			and Workspace.CurrentCamera == v.instance
			and (cframe2 == nil or previousCamera.CFrame == cframe2)
		then
			previousCamera.CFrame = v.cframe
			previousCamera.Focus = v.focus
			previousCamera.FieldOfView = v.fieldOfView
			previousCamera.FieldOfViewMode = v.fieldOfViewMode
			previousCamera.CameraType = v.cameraType
		end
		cframe2 = nil
		local previousAvatarMomentCamera = currentAvatarMomentCamera
		currentAvatarMomentCamera = nil
		if previousAvatarMomentCamera ~= nil then
			if Workspace.CurrentCamera == previousAvatarMomentCamera then
				Workspace.CurrentCamera = nil
			end
			previousAvatarMomentCamera:Destroy()
		end
	end

	local function moveToViewportFrame(lastOwner) -- 1 equivalent call inferred from this helper
		if lastOwner.worldModel.Parent == nil then
			return
		end
		local root = lastOwner.scene.root
		root:PivotTo(CFrame.identity)
		root.Parent = lastOwner.worldModel
	end

	local function moveToWorkspace(owner) -- 1 equivalent call inferred from this helper
		local root = owner.scene.root
		root.Parent = Workspace
		root:PivotTo(cframe)
	end

	local function setOwner(owner) -- 2 equivalent calls inferred from this helper
		if owner == lastOwner then
			return
		end
		local previousOwner = lastOwner
		lastOwner = owner

		if owner == nil then
			releaseCamera()
		end
		if previousOwner ~= nil then
			moveToViewportFrame(previousOwner) -- inferred equivalent call
		end
		if owner ~= nil then
			if previousOwner == nil then
				acquireCamera() -- inferred equivalent call
			end
			moveToWorkspace(owner) -- inferred equivalent call
		end
	end

	local function updateWorkspaceCamera(lastOwner, y: number)
		local currentCamera2 = currentCamera
		if currentCamera2 == nil or Workspace.CurrentCamera ~= currentCamera2 then
			return
		end
		local camera = lastOwner.scene.camera
		local y2 = 0
		if y > 0 then
			y2 = (lastOwner.page.AbsolutePosition.Y - lastOwner.pager.AbsolutePosition.Y) * getStudsPerPixel(camera, y) -- inferred equivalent call
		end

		currentCamera2.CameraType = Enum.CameraType.Scriptable

		currentCamera2.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
		currentCamera2.FieldOfView = camera.FieldOfView
		currentCamera2.CFrame = cframe * camera.CFrame * CFrame.new(0, y2, 0)
		currentCamera2.Focus = cframe * camera.Focus
		cframe2 = currentCamera2.CFrame
	end

	local function updateViewportCamera(data, y: number)
		local camera = data.scene.camera
		local viewportCamera = data.viewportCamera
		local y2 = data.viewportFrame.AbsoluteSize.Y
		viewportCamera.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
		if y <= 0 or y2 <= 0 then
			viewportCamera.FieldOfView = camera.FieldOfView
			viewportCamera.CFrame = camera.CFrame
			return
		end
		local v = math.tan(math.rad(camera.FieldOfView) / 2)
		viewportCamera.FieldOfView = math.deg(math.atan(v * y2 / y) * 2)

		local dy = data.viewportFrame.AbsolutePosition.Y - data.page.AbsolutePosition.Y
		local sum = guiToViewportY(data.pager.AbsolutePosition.Y) + dy + y2 / 2 -- inferred equivalent call
		local difference = sum - y / 2
		viewportCamera.CFrame = camera.CFrame * CFrame.new(0, -difference * getStudsPerPixel(camera, y), 0) -- inferred equivalent call
	end

	local function setViewportFrameVisible(state, viewportFrameVisible: boolean) -- 2 equivalent calls inferred from this helper
		if state.viewportFrameVisible ~= viewportFrameVisible then
			state.viewportFrameVisible = viewportFrameVisible
			state.viewportFrame.Visible = viewportFrameVisible
		end
	end

	local function isCameraTakenOver(): boolean -- 1 equivalent call inferred from this helper
		local currentCamera2 = currentCamera
		return currentCamera2 ~= nil
			and cframe2 ~= nil
			and (Workspace.CurrentCamera ~= currentCamera2 or currentCamera2.CFrame ~= cframe2)
	end

	local function step(): boolean
		if isCameraTakenOver() then -- inferred equivalent call
			flag = true
			result = nil
		end

		local pager
		local maxValue = -1
		for _, value in valuesByKey do
			local v = if value.isOnScreen then byPager[value.pager] else nil
			if v ~= nil and v > maxValue then
				pager = value.pager
				maxValue = v
			end
		end

		local foundItem
		local coverage = 0
		local coverage2 = 0
		for _, item in list do
			item.coverage = if item.presence.isOnScreen and item.pager == pager then getCoverage(item) else 0 -- inferred equivalent call
			if item == lastOwner then
				coverage2 = item.coverage
			end
			if coverage < item.coverage then
				foundItem = item
				coverage = item.coverage
			end
		end

		local currentOwner = lastOwner
		if currentOwner == nil or coverage2 <= 0 or coverage > coverage2 + 0.1 then
			currentOwner = foundItem
		end
		if flag then
			currentOwner = nil
		end
		setOwner(currentOwner) -- inferred equivalent call
		if coverage <= 0 then
			flag = false
		end

		local currentCamera = Workspace.CurrentCamera
		local y = if currentCamera ~= nil then currentCamera.ViewportSize.Y else 0
		for _, item in list do
			setViewportFrameVisible(item, item.coverage > 0) -- inferred equivalent call
			if item ~= lastOwner and item.coverage > 0 then
				updateViewportCamera(item, y)
			end
		end
		if lastOwner ~= nil then
			updateWorkspaceCamera(lastOwner, y)
		end
		return coverage > 0
	end

	local function stopRendering() -- 2 equivalent calls inferred from this helper
		if renderSteppedConnection ~= nil then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
	end

	local function stopWatchingForMovement() -- 3 equivalent calls inferred from this helper
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
	end

	local refresh

	local function watchForMovement()
		stopRendering() -- inferred equivalent call
		stopWatchingForMovement() -- inferred equivalent call
		for _, item in list do
			if item.presence.isOnScreen then
				table.insert(
					connections,
					item.page:GetPropertyChangedSignal("AbsolutePosition"):Connect(refresh)
				)

				table.insert(connections, item.page:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh))
				table.insert(connections, item.pager:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh))
			end
		end
	end

	local function onRenderStepped()
		if not step() then
			watchForMovement()
		end
	end

	function refresh()
		local found = false
		for _, item in list do
			if item.presence.isOnScreen then
				found = true
				break
			end
		end
		if found then
			if step() then
				stopWatchingForMovement() -- inferred equivalent call
				if renderSteppedConnection == nil then
					renderSteppedConnection = RunService.RenderStepped:Connect(onRenderStepped)
				end
			else
				watchForMovement()
			end
		else
			stopRendering() -- inferred equivalent call
			stopWatchingForMovement() -- inferred equivalent call

			flag = false
			setOwner(nil) -- inferred equivalent call
			for _, state in list do
				setViewportFrameVisible(state, false) -- inferred equivalent call
			end
		end
	end

	local function updatePagerOrder(pager)
		local count2 = 0
		for _, value in valuesByKey do
			if value.pager == pager and value.isOnScreen then
				count2 += 1
			end
		end
		if count2 == 0 then
			byPager[pager] = nil
		elseif byPager[pager] == nil then
			count += 1
			byPager[pager] = count
		end
	end

	local function retainPage(page)
		local value = valuesByKey[page]
		if value ~= nil then
			value.refCount += 1
			return value
		end
		local scrollingFrame = page:FindFirstAncestorWhichIsA("ScrollingFrame")
		local v = {
			page = page,
			pager = if scrollingFrame ~= nil then scrollingFrame else page,
			isOnScreen = false,
			refCount = 1,
			disconnectOnScreen = function() end,
		}
		valuesByKey[page] = v
		v.disconnectOnScreen = observeGuiOnScreen(page, function(isOnScreen: boolean)
			v.isOnScreen = isOnScreen
			updatePagerOrder(v.pager)
			refresh()
		end)
		return v
	end

	local function releasePage(state) -- 2 equivalent calls inferred from this helper
		state.refCount -= 1
		if state.refCount > 0 then
			return
		end
		state.disconnectOnScreen()
		valuesByKey[state.page] = nil
		updatePagerOrder(state.pager)
		refresh()
	end

	local function trackPage(page)
		local state = retainPage(page)
		local flag = true
		return function()
			if flag then
				flag = false
				releasePage(state) -- inferred equivalent call
			end
		end
	end

	local function register(data)
		local avatarMomentViewportCamera = Instance.new("Camera")
		avatarMomentViewportCamera.Name = "AvatarMomentViewportCamera"
		avatarMomentViewportCamera.Parent = data.viewportFrame
		data.viewportFrame.CurrentCamera = avatarMomentViewportCamera
		avatarMomentViewportCamera.CFrame = data.scene.camera.CFrame
		avatarMomentViewportCamera.FieldOfView = data.scene.camera.FieldOfView
		data.scene.root.Parent = data.worldModel

		local presence = retainPage(data.page)
		local v = {
			scene = data.scene,
			page = data.page,
			viewportFrame = data.viewportFrame,
			worldModel = data.worldModel,
			pager = presence.pager,
			presence = presence,
			viewportCamera = avatarMomentViewportCamera,
			coverage = 0,
			viewportFrameVisible = nil,
		}
		table.insert(list, v)
		refresh()

		local flag = true
		return function()
			if not flag then
				return
			end
			flag = false

			if lastOwner == v then
				lastOwner = nil
				releaseCamera()
			end
			local index = table.find(list, v)
			if index ~= nil then
				table.remove(list, index)
			end
			if v.viewportFrame.CurrentCamera == avatarMomentViewportCamera then
				v.viewportFrame.CurrentCamera = nil
			end
			avatarMomentViewportCamera:Destroy()
			releasePage(presence) -- inferred equivalent call
			refresh()
		end
	end

	local function getOwnerScene()
		return if lastOwner ~= nil then lastOwner.scene else nil
	end

	return {
		trackPage = trackPage,
		register = register,
		getOwnerScene = getOwnerScene,
	}
end

return createAvatarSceneStage