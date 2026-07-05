

RegisterCommand("dev_menu_open", function()
    print(1)
    PropMenu:open()
    print(2)
end)

RegisterCommand("dev_menu_close", function()
    PropMenu:close()
end)

RegisterCommand("dev_menu", function()
    PropMenu:toggle()
end)


local model = `prop_mp_cone_02`
RegisterCommand('testGizmo', function()
    local offset = GetEntityCoords(PlayerPedId()) + GetEntityForwardVector(PlayerPedId()) * 3
    
    local obj = CreateObject(model, offset.x, offset.y, offset.z, false, false, false)
    
    local objGizmo = Gizmo.new(obj)
    objGizmo:activate()
    while objGizmo:isActive() do
        Wait(100)
        print("=====")
        print("Position: ", objGizmo:position())
        print("Rotation: ", objGizmo:rotation())
    end
end)