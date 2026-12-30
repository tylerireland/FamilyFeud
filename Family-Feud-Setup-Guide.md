# Family Feud Setup & Quick Start Guide

Follow these steps to host and connect players to your local Family Feud game.

## 1. Find Your Local IP Address
1. Double-click **`GetIPAddress.bat` file**
3. Note down this IP address (for example, `192.168.1.50`) and keep the window open for reference or close it when finished.

## 2. Launch the Game Server
1. Launch **FamilyFeud.exe** to start the local game and server.

## 3. Connect Players & Host via Web Browser
Open a web browser on any device connected to the **same local network (Wi-Fi)** and navigate to the appropriate URL using the IP address from Step 1:

| Role | URL Format | Example (`192.168.1.50`) |
| :--- | :--- | :--- |
| **Player 1** | `http://<ip-address>:8080/p1` | `http://192.168.1.50:8080/p1` |
| **Player 2** | `http://<ip-address>:8080/p2` | `http://192.168.1.50:8080/p2` |
| **Host** | `http://<ip-address>:8080/host` | `http://192.168.1.50:8080/host` |

### Quick Tips
* Replace `<ip-address>` with the exact numbers shown in Step 1 (do not include the `<` or `>` brackets).
* Make sure all phones, tablets, or laptops joining the game are on the same local network as the host PC.

## 4. Adding & Updating Game Prompts

To add new questions or edit existing ones, open `questions/FamilyFeudQuestionDatabase.csv`. Each line of the file represents one prompt
    i.e. Prompt,Answer One, Score One, Answer Two, Score Two, Answer Three, Score Three, ... Answer Eight, Score Eight

### Required Syntax
To add new prompts