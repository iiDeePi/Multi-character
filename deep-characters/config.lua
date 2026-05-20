Config = {
    UseMugShotBase64 = true,

    NewSpawn = {
        id = 1,
        label = locale("CHARACTER_CREATION"),
        location = { x = -1639.109, y = -1304.996, z = 88.71, h = 80.70 },
    },
    ICUSpawn = {
        id = 1,
        icon = 'hospital',
        label = "Los Santos Intensive Care Unit",
        location = { x = -300.0, y = -575.8, z = 37.3, h = 123.9 },
        event = "Hospital:SpawnICU",
    },
    DefaultSpawns = {
        {
            id = 1,
            label = "docks-1",
            location = { x = -610.05, y = -2288.65, z = 13.93, h = 172.91 },
        },
        {
            id = 2,
            label = "docks-2",
            location = { x = -637.67, y = -2272.62, z = 5.93, h = 232.44 },
        },
        {
            id = 3,
            label = "docks-3",
            location = { x = -460.64, y = -2054.08, z = 15.29, h = 68.03 },
        },
        {
            id = 4,
            label = "docks-4",
            location = { x = -89.70, y = -1987.12, z = 18.01, h = 232.44 },
        },
        {
            id = 5,
            label = "docks-5",
            location = { x = 213.51, y = -2034.11, z = 18.36, h = 127.56 },
        },
        {
            id = 6,
            label = "docks-6",
            location = { x = 486.92, y = -2308.92, z = 5.91, h = 36.85 },
        },
        {
            id = 7,
            label = "docks-7",
            location = { x = 373.24, y = -2615.00, z = 12.18, h = 181.42 },
        },
        {
            id = 8,
            label = "docks-8",
            location = { x = 297.31, y = -2797.36, z = 6.04, h = 121.89 },
        },
        {
            id = 9,
            label = "docks-9",
            location = { x = 248.04, y = -2939.99, z = 5.82, h = 189.92 },
        },
        {
            id = 10,
            label = "docks-10",
            location = { x = 235.70, y = -2942.44, z = 5.94, h = 218.27 },
        },
        {
            id = 11,
            label = "docks-11",
            location = { x = 151.45, y = -3002.47, z = 7.02, h = 2.83 },
        },
        {
            id = 12,
            label = "docks-12",
            location = { x = 150.53, y = -2960.00, z = 7.22, h = 113.39 },
        },
        {
            id = 13,
            label = "docks-13",
            location = { x = 159.20, y = -3093.44, z = 5.99, h = 286.30 },
        },
        {
            id = 14,
            label = "docks-14",
            location = { x = 165.43, y = -3125.63, z = 5.89, h = 266.46 },
        },
        {
            id = 15,
            label = "docks-15",
            location = { x = 191.49, y = -3141.45, z = 5.77, h = 11.34 },
        },
        {
            id = 16,
            label = "docks-16",
            location = { x = 217.86, y = -3135.35, z = 5.77, h = 31.18 },
        },
        {
            id = 17,
            label = "docks-17",
            location = { x = 264.21, y = -3130.06, z = 5.77, h = 348.66 },
        },
        {
            id = 18,
            label = "docks-18",
            location = { x = 288.28, y = -3027.19, z = 5.81, h = 291.97 },
        },
    },


    Selections = {

        {
            Hidden = vector3(-686.875, -404.071, 63.522),

            Characters = {
                {
                    Location = vec4(-675.755, -401.236, 63.522, 233.324),

                    Animation = {
                        Dictionary = "amb@world_human_leaning@female@wall@back@holding_elbow@idle_a",
                        Anim = "idle_a",
                        Pos = vec3(-675.755, -401.236, 63.522),
                        Rot = vec3(0.000000, -0.000000, 233.324),
                        isAdvanced = true,
                        Flag = 1
                    }
                },
                {
                    Location = vec4(-676.956, -397.703, 63.628, 130.032),

                    Animation = {
                        Dictionary = "switch@trevor@scares_tramp",
                        Anim = "trev_scares_tramp_idle_tramp",
                        Pos = vec3(-676.956, -397.703, 63.628),
                        Rot = vec3(0.000000, -0.000000, 130.032),
                        isAdvanced = true,
                        Flag = 1
                    }
                },
                {
                    Location = vec4(-679.030, -399.444, 63.522, 0.000),

                    Animation = {
                        Dictionary = "timetable@ron@ig_3_couch",
                        Anim = "base",
                        Pos = vec3(-679.030, -399.444, 63.522),
                        Rot = vec3(0.000000, -0.000000, 0.000),
                        isAdvanced = true,
                        Flag = 1
                    }
                },
                {
                    Location = vec4(-676.835, -399.884, 63.522, 59.457),

                    Animation = {
                        Dictionary = "reck@sitfloor@floorchill1",
                        Anim = "floorchill1",
                        Pos = vec3(-676.835, -399.884, 63.522),
                        Rot = vec3(0.000000, -0.000000, 59.457),
                        isAdvanced = true,
                        Flag = 1
                    }
                },
            },

            Cameras = {
                {
                    Location = vector3(-679.80578613281, -396.65716552734, 62.965244293213), Rotation = vector3(2.992125838995, 0.0, -134.45669186115), Fov = 50.0
                }
            }
        },
    }
}

local isCharCreationOnly = GetConvarInt("allowOnlyCharacterCreation", 0) == 1
if isCharCreationOnly then
    Config.DefaultSpawns = {
        {
            id = 1,
            label = "char-creation-day-1",
            location = { x = 456.551, y = -808.853, z = 27.521, h = 110.542 },
        },
        {
            id = 2,
            label = "char-creation-day-2",
            location = { x = 462.229, y = -730.068, z = 27.358, h = 200.231 },
        }
    }
end

Config.BusStops = {
    {
        Name = `prop_busstop_04`,
        Position = {
            X = -267.94165,
            Y = -824.3837,
            Z = 30.842802
        },
        Rotation = {
            X = 0.0,
            Y = -0.0,
            Z = -110.52896
        }
    },
    {
        Name = `prop_busstop_04`,
        Position = {
            X = -250.16788,
            Y = -887.0839,
            Z = 29.626638
        },
        Rotation = {
            X = -0.042871296,
            Y = -1.9277103,
            Z = 160.13495
        }
    },
    {
        Name = `prop_busstop_04`,
        Position = {
            X = -176.14642,
            Y = -818.4987,
            Z = 30.115576
        },
        Rotation = {
            X = -0.5000238,
            Y = -1.82106,
            Z = 69.470795
        }
    },
    {
        Name = `prop_busstop_02`,
        Position = {
            X = 115.48283,
            Y = -781.3399,
            Z = 30.419027
        },
        Rotation = {
            X = 0.0,
            Y = -0.0,
            Z = -19.999971
        }
    },
    {
        Name = `prop_busstop_02`,
        Position = {
            X = -248.33105,
            Y = -713.4299,
            Z = 32.545326
        },
        Rotation = {
            X = -0.79944235,
            Y = -0.80083954,
            Z = 69.4719
        }
    },
    {
        Name = `prop_busstop_02`,
        Position = {
            X = 303.92725,
            Y = -765.24115,
            Z = 28.315245
        },
        Rotation = {
            X = -0.0,
            Y = 0.0,
            Z = 71.69473
        }
    },
    {
        Name = `prop_busstop_02`,
        Position = {
            X = 356.26212,
            Y = -1067.5596,
            Z = 28.580488
        },
        Rotation = {
            X = 0.0,
            Y = -0.0,
            Z = 180.0
        }
    },
    {
        Name = `prop_busstop_02`,
        Position = {
            X = 257.09158,
            Y = -1118.581,
            Z = 28.343298
        },
        Rotation = {
            X = 0.0,
            Y = -0.0,
            Z = -0.31638777
        }
    },
    {
        Name = `prop_busstop_05`,
        Position = {
            X = 774.567,
            Y = -1755.2087,
            Z = 28.442974
        },
        Rotation = {
            X = 0.0,
            Y = 0.0,
            Z = 174.86333
        }
    },
    {
        Name = `prop_busstop_05`,
        Position = {
            X = 822.17474,
            Y = -1638.7849,
            Z = 29.30177
        },
        Rotation = {
            X = -2.8863233E-05,
            Y = -3.3175251,
            Z = 85.000015
        }
    },
    {
        Name = `prop_busstop_05`,
        Position = {
            X = 932.195,
            Y = -1749.2512,
            Z = 30.072283
        },
        Rotation = {
            X = 0.069683835,
            Y = -1.3336581,
            Z = -2.9921954
        }
    },
    {
        Name = `prop_busstop_05`,
        Position = {
            X = 879.0221,
            Y = -1769.7881,
            Z = 28.922626
        },
        Rotation = {
            X = 0.5391694,
            Y = 0.92511153,
            Z = 174.86333
        }
    },
    {
        Name = `prop_busstop_05`,
        Position = {
            X = 785.1932,
            Y = -1369.4587,
            Z = 25.5466
        },
        Rotation = {
            X = 0.19998974,
            Y = 1.190656,
            Z = 90.00006
        }
    },
    {
        Name = `prop_busstop_05`,
        Position = {
            X = 810.355,
            Y = -1352.3915,
            Z = 25.262451
        },
        Rotation = {
            X = -4.802782E-07,
            Y = -0.64547634,
            Z = -89.99992
        }
    },
    {
        Name = `prop_busstop_05`,
        Position = {
            X = 767.8817,
            Y = -941.633,
            Z = 24.632202
        },
        Rotation = {
            X = -0.04723178,
            Y = 0.9971588,
            Z = 94.99895
        }
    },
    {
        Name = `prop_busstop_05`,
        Position = {
            X = 788.6035,
            Y = -776.33673,
            Z = 25.345108
        },
        Rotation = {
            X = -0.43399042,
            Y = 0.21375445,
            Z = -90.000084
        }
    },
    {
        Name = `prop_busstop_05`,
        Position = {
            X = -110.472595,
            Y = -1685.6722,
            Z = 28.227314
        },
        Rotation = {
            X = -0.0,
            Y = 0.0,
            Z = 49.741783
        }
    },
    {
        Name = `prop_busstop_02`,
        Position = {
            X = 57.492508,
            Y = -1540.314,
            Z = 28.344694
        },
        Rotation = {
            X = 0.0,
            Y = -0.0,
            Z = -130.00005
        }
    },
    {
        Name = `prop_busstop_02`,
        Position = {
            X = 366.82098,
            Y = -1786.5677,
            Z = 28.19925
        },
        Rotation = {
            X = 0.0,
            Y = -0.0,
            Z = -130.00005
        }
    },
    {
        Name = `prop_busstop_05`,
        Position = {
            X = 438.57758,
            Y = -2032.654,
            Z = 22.479015
        },
        Rotation = {
            X = -2.456219,
            Y = 1.7150083,
            Z = 134.29172
        }
    },
    {
        Name = `prop_busstop_02`,
        Position = {
            X = -697.10443,
            Y = -1.262863,
            Z = 37.224503
        },
        Rotation = {
            X = 4.2861557E-05,
            Y = -1.3999515,
            Z = 21.8051
        }
    },
    {
        Name = `prop_busstop_04`,
        Position = {
            X = -504.8988,
            Y = 23.778746,
            Z = 43.769794
        },
        Rotation = {
            X = -0.68740743,
            Y = -0.8350032,
            Z = 4.3302274
        }
    },
    {
        Name = `prop_busstop_02`,
        Position = {
            X = -931.6797,
            Y = -119.69078,
            Z = 36.747555
        },
        Rotation = {
            X = -0.0,
            Y = 0.0,
            Z = 26.805182
        }
    },
    {
        Name = `prop_busstop_02`,
        Position = {
            X = -1168.8542,
            Y = -398.01917,
            Z = 34.554802
        },
        Rotation = {
            X = -0.11048447,
            Y = 2.545022,
            Z = -171.44833
        }
    },
    {
        Name = `prop_busstop_02`,
        Position = {
            X = -1419.5776,
            Y = -89.642944,
            Z = 51.52741
        },
        Rotation = {
            X = -0.0,
            Y = 0.0,
            Z = 21.748148
        }
    },
}

Config.SpawnInit = {
    Camera = {
        Location = vector3(657.68670654297, -237.34809875488, 63.780967712402),
        Rotation = vector3(1.8582677096128, 0.0, 106.48818808794),
    },
    PedCoords = vector3(682.755, -233.069, 47.229)
}

exports("GetConfig", function(varName)
    return Config[varName]
end)