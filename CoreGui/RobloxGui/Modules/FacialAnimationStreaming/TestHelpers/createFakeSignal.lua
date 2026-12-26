local function createFakeSignal()
	local byConnection = {}
	local fakeSignal = {}

	function fakeSignal:Connect(p)
		local connection = { Connected = true }
		byConnection[connection] = p
		function connection.Disconnect()
			connection.Connected = false
			byConnection[connection] = nil
		end
		return connection
	end
	fakeSignal.connect = fakeSignal.Connect

	function fakeSignal:Fire(...)
		local dict = {}
		for k, v in byConnection do
			dict[k] = v
		end
		for k, fn in dict do
			if k.Connected then
				fn(...)
			end
		end
	end

	function fakeSignal:getListenerCount()
		local count = 0
		for _ in byConnection do
			count += 1
		end
		return count
	end

	return fakeSignal
end

return createFakeSignal