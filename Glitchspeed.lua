-- LocalScript trong StarterPlayer -> StarterPlayerScripts
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- CẤU HÌNH THÔNG SỐ
local BASE_SPEED = 16          -- Tốc độ bình thường của Roblox
local MAX_SPEED = 150          -- Tốc độ tối đa có thể đạt được khi glitch
local ACCELERATION = 0.5       -- Tốc độ tăng lên sau mỗi khung hình (tăng dần từ từ)

local currentSpeed = BASE_SPEED

-- Hàm kiểm tra xem nhân vật có đang nhảy/ở trên không hay không
local function isJumping()
	local state = humanoid:GetState()
	return state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall
end

-- Hàm kiểm tra xem người chơi có đang di chuyển sang trái hoặc phải không
local function isMovingLeftOrRight()
	local moveDirection = humanoid.MoveDirection
	if moveDirection.Magnitude > 0 then
		local camera = workspace.CurrentCamera
		if camera then
			-- Chuyển đổi hướng di chuyển về hệ tọa độ của Camera để biết chính xác Trái/Phải
			local relativeMove = camera.CFrame:VectorToObjectSpace(moveDirection)
			-- relativeMove.X âm là bên trái, dương là bên phải
			return math.abs(relativeMove.X) > 0.5 
		end
	end
	return false
end

-- Hàm kiểm tra xem người chơi có đang dùng Emote hay không
local function isEmoting()
	-- Kiểm tra xem có bất kỳ Animation nào đang chạy (ngoại trừ các animation mặc định như Walk, Idle, Run)
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if animator then
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			-- Lọc bỏ các animation di chuyển cơ bản để nhận diện Emote
			if track.Name ~= "WalkAnim" and track.Name ~= "RunAnim" and track.Name ~= "Idle" and track.Name ~= "JumpAnim" and track.Name ~= "FallAnim" then
				return true
			end
		end
	end
	return false
end

-- Hàm kiểm tra xem có đang cầm món đồ (Tool) nào không
local function isHoldingTool()
	return character:FindFirstChildOfClass("Tool") ~= nil
end

-- Cập nhật nhân vật khi hồi sinh
player.CharacterAdded:Connect(function(newCharacter)
	character = newCharacter
	humanoid = character:WaitForChild("Humanoid")
	currentSpeed = BASE_SPEED
end)

-- Vòng lặp kiểm tra điều kiện mỗi khung hình
RunService.Heartbeat:Connect(function()
	if not humanoid or humanoid.Health <= 0 then return end
	
	-- KIỂM TRA ĐỦ 4 ĐIỀU KIỆN
	local hasEmote = isEmoting()
	local hasTool = isHoldingTool()
	local holdingJump = isJumping()
	local movingSide = isMovingLeftOrRight()
	
	if hasEmote and hasTool and holdingJump and movingSide then
		-- Nếu thỏa mãn tất cả, cộng dồn tốc độ từ từ
		if currentSpeed < MAX_SPEED then
			currentSpeed = currentSpeed + ACCELERATION
		end
		humanoid.WalkSpeed = currentSpeed
	else
		-- Nếu thiếu bất kỳ điều kiện nào, reset về tốc độ gốc ngay lập tức
		currentSpeed = BASE_SPEED
		humanoid.WalkSpeed = BASE_SPEED
	end
end)
