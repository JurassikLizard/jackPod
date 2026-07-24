Install dependencies:
```bash
sudo apt update
sudo apt install qt6-base-dev qt6-declarative-dev qml6-module-qtquick qml6-module-qtquick-window cmake build-essential
```

Build & verify
```bash
cmake -B build -S .
cmake --build build
./build/jACK
```

jACK/
├── CMakeLists.txt
├── src/
│   ├── main.cpp
│   ├── MenuItem.h
│   ├── MenuTree.cpp
│   ├── ActionStub.h
│   ├── ActionStub.cpp
│   ├── MenuListModel.h
│   ├── MenuListModel.cpp
│   ├── InputController.h
│   ├── InputController.cpp
│   ├── NavigationController.h
│   └── NavigationController.cpp
└── qml/
    ├── Main.qml
    └── MenuView.qml
