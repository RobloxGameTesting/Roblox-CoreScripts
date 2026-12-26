local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local HttpService = game:GetService("HttpService")

local React = require(parent.React)
local EditProfileBackground = require(parent.EditProfileBackground)

local AvatarSpin = script.Parent.Parent.AvatarSpin
local AvatarSpinPhysics = require(AvatarSpin.AvatarSpinPhysics)
local CalloutLayout = require(AvatarSpin.CalloutLayout)
local CalloutScoring = require(AvatarSpin.CalloutScoring)
local Easing = require(AvatarSpin.Easing)
local ItemAnchors = require(AvatarSpin.ItemAnchors)
local PinSeparation = require(AvatarSpin.PinSeparation)
local ItemVisibility = require(AvatarSpin.ItemVisibility)
local ViewportProjection = require(AvatarSpin.ViewportProjection)
local GetInspectAvatarSpinIntroStore = require(ProfilePlatform.Stores.GetInspectAvatarSpinIntroStore)
local SpinnableAvatarViewportView = require(script.Parent.SpinnableAvatarViewportView)
local useSpinDragInput = require(script.Parent.useSpinDragInput)

local vector2 = Vector2.new(140, 60)

local v = table.freeze({})

local function useSpinRenderLoop(data)
	local scene = data.scene
	local physicsRef = data.physicsRef
	local baseCFrameRef = data.baseCFrameRef
	local dragRef = data.dragRef
	local wasThrownRef = data.wasThrownRef
	local isClosingRef = data.isClosingRef
	local focusedIdRef = data.focusedIdRef
	local itemAnchors = data.itemAnchors
	local rankingById = data.rankingById
	local coverageById = data.coverageById
	local runService = data.runService
	local snapHapticOverride = data.snapHapticOverride
	local setShowHint = data.setShowHint

	local placements, setPlacements = React.useState({})
	local areCalloutsShown, setAreCalloutsShown = React.useState(false)
	local pinStates, setPinStates = React.useBinding({})
	local ref = React.useRef({})
	local ref2 = React.useRef({})

	local ref3 = React.useRef(false)

	local ref4 = React.useRef(false)
	local ref5 = React.useRef({})
	local ref6 = React.useRef({})
	local ref7 = React.useRef(false)
	local ref8 = React.useRef(data.onCalloutsRevealed)
	ref8.current = data.onCalloutsRevealed

	React.useEffect(function()
		ref7.current = true
	end, { data.focusedId })

	local callback = React.useCallback(
		function(items, p, p2)
			local v = {}
			local list = {}
			local pins = {}
			local current = ref5.current
			for _, item in items do
				if current[item.itemId] then
					continue
				end
				if item.weight > CalloutScoring.PIN_WEIGHT then
					table.insert(pins, { id = item.itemId, x = item.position.X, y = item.position.Y })
				end
				local entry = rankingById[item.itemId]
				local flag = item.itemId == focusedIdRef.current
				if entry and CalloutScoring.isEligible(item.weight, ref.current[item.itemId] == true, flag) then
					local v2 = {
						id = item.itemId,
						x = item.position.X,
						y = item.position.Y,
						score = CalloutScoring.score(
							item.weight,
							entry.statusKind,
							coverageById[item.itemId] or 1,
							entry.priceRank
						),
					}
					local v3 = CalloutScoring.isLastResort(entry.statusKind) and not flag
					table.insert(if v3 then list else v, v2)
				end
			end

			local v2 = {
				viewportSize = p.viewportSize,
				cardSize = vector2,
				margin = 8,
				top = 56,
				bottom = 8,
				gap = 6,
				maxCount = 4,
				avatarRect = ViewportProjection.projectBounds(p2, p),
				pins = pins,
				focusId = focusedIdRef.current,
				previousKeys = ref2.current,
			}
			local layout = CalloutLayout.layout(v, v2)
			if #layout == 0 and #list > 0 then
				layout = CalloutLayout.layout(list, v2)
			end

			local current2 = {}
			for _, v3 in layout do
				current2[v3.id] = true
				ref2.current[v3.id] = v3.key
			end
			ref.current = current2
			return layout
		end,
		{ rankingById, coverageById }
	)

	React.useEffect(
		function()
			if not scene or not physicsRef.current then
				return nil
			end
			local character = scene.character
			local current = baseCFrameRef.current
			local raycastCheck = ItemVisibility.createRaycastCheck(scene.worldModel, character)
			local angle
			local elapsed = 0
			local elapsed2 = 0
			local v2 = 0.2
			local flag = false
			local currentHapticEffect

			local fn = snapHapticOverride or function()
				pcall(function()
					if not currentHapticEffect then
						local hapticEffect = Instance.new("HapticEffect")
						hapticEffect.Type = Enum.HapticEffectType.UIClick
						hapticEffect.Parent = scene.worldModel
						currentHapticEffect = hapticEffect
					end
					currentHapticEffect:Play()
				end)
			end
			local flag2 = true
			local viewportSize
			local v3 = pinStates:getValue()

			local name = "InspectAvatarSpin_" .. HttpService:GenerateGUID(false)

			runService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 1, function(dt: number)
				local physicsRefCurrent = physicsRef.current
				physicsRefCurrent:update(dt)
				if physicsRefCurrent.angle ~= angle then
					angle = physicsRefCurrent.angle
					character:PivotTo(current * CFrame.Angles(0, math.rad(physicsRefCurrent.angle), 0))
				end

				local v4 = {
					rootCFrame = character:GetPivot(),
					cameraCFrame = scene.camera.CFrame,
					fieldOfView = scene.camera.FieldOfView,
					viewportSize = scene.viewportFrame.AbsoluteSize,
				}
				if v4.viewportSize ~= viewportSize then
					viewportSize = v4.viewportSize
					flag2 = true
				end
				if isClosingRef.current then
					if v3 ~= v then
						v3 = v
						setPinStates(v)
					end
					return
				end
				local result = ItemVisibility.evaluate(itemAnchors, v4, raycastCheck)
				local list = {}
				for _, v5 in result do
					if v5.weight <= CalloutScoring.PIN_WEIGHT then
						continue
					end
					local entry = rankingById[v5.itemId]

					local score
					if entry then
						score = CalloutScoring.score(
							v5.weight,
							entry.statusKind,
							coverageById[v5.itemId] or 1,
							entry.priceRank
						)
					else
						score = 0
					end

					local v6
					if v5.itemId == focusedIdRef.current then
						v6 = 2_000_000
					elseif ref.current[v5.itemId] then
						v6 = 1_000_000
					else
						v6 = 0
					end

					table.insert(list, {
						id = v5.itemId,
						position = v5.position,
						priority = score + v6,
					})
				end
				local resolved = PinSeparation.resolve(list, {
					minDistance = 20,
					hysteresis = 4,
					previouslyHidden = ref5.current,
				})
				ref5.current = resolved

				local focusedIdRefCurrent = focusedIdRef.current
				local valuesByKey = {}
				for _, v5 in result do
					local isFocused = v5.itemId == focusedIdRefCurrent
					local opacity
					if resolved[v5.itemId] then
						opacity = 0
					else
						opacity = Easing.smoothstep(CalloutScoring.PIN_WEIGHT, 0.55, v5.weight)
					end
					valuesByKey[v5.itemId] = {
						position = v5.position,
						opacity = opacity,
						isFocused = isFocused,
					}
				end
				if not PinSeparation.pinStatesEqual(valuesByKey, v3) then
					v3 = valuesByKey
					setPinStates(valuesByKey)
				end

				if ref7.current then
					ref7.current = false
					flag2 = true
				end

				if not physicsRefCurrent:isSettled() then
					elapsed = 0
					elapsed2 = 0
					flag2 = true
					ref4.current = false
					if ref3.current then
						ref3.current = false
						setAreCalloutsShown(false)
					end
					return
				end
				elapsed += dt

				v2 -= dt
				if ref3.current and not flag2 and v2 <= 0 then
					v2 = 0.2
					local list2 = {}
					for id, value in valuesByKey do
						if value.opacity > 0 then
							table.insert(list2, { id = id, x = value.position.X, y = value.position.Y })
						end
					end

					local clones = {}
					for _, v5 in ref6.current do
						if v5.id ~= focusedIdRef.current then
							local value = valuesByKey[v5.id]
							local clone = table.clone(v5)
							if value then
								clone.anchorX = value.position.X
								clone.anchorY = value.position.Y
							end
							table.insert(clones, clone)
						end
					end
					if #CalloutLayout.findProblems(clones, list2) > 0 then
						flag2 = true
						elapsed = 0.14
						v2 = 0.5
					end
				end

				if wasThrownRef.current then
					wasThrownRef.current = false
					local angle2 = AvatarSpinPhysics.normalizeAngle(physicsRefCurrent.angle)
					local v5 = math.round(angle2 / 90) * 90
					if math.abs(angle2 - v5) < AvatarSpinPhysics.SNAP_TOLERANCE_DEGREES then
						fn()
					end
				end

				if
					not flag
					and not dragRef.current
					and not GetInspectAvatarSpinIntroStore(false).getHasDragged(false)
				then
					elapsed2 += dt
					if elapsed2 >= 1.5 then
						flag = true
						setShowHint(true)
					end
				end
				if flag2 and elapsed >= 0.14 then
					flag2 = false
					ref3.current = true
					local current2 = callback(result, v4, character)
					ref6.current = current2
					setPlacements(current2)
					setAreCalloutsShown(true)
					local refCurrent = ref8.current
					if not ref4.current and #current2 > 0 then
						ref4.current = true
						if refCurrent then
							refCurrent(current2)
						end
					end
				end
			end)

			return function()
				runService:UnbindFromRenderStep(name)
				if currentHapticEffect then
					currentHapticEffect:Destroy()
				end
			end
		end,
		{
			scene,
			itemAnchors,
			rankingById,
			coverageById,
			callback,
			runService,
			pinStates,
			setPinStates,
			snapHapticOverride,
			setShowHint,
		}
	)

	return {
		placements = placements,
		areCalloutsShown = areCalloutsShown,
		pinStates = pinStates,
		revealedRef = ref3,
		placementsRef = ref6,
	}
end

return useSpinRenderLoop