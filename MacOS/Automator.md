# Open a File or Folder in VS Code with a Quick Action

Adds an **Open in VSCode** item to the right-click menu of Finder.

1. Launch Automator and select **Quick Action** (or **File > New > Quick Action** if Automator is already open).

    ![Select Quick Action](../Images/Automator1.png)

2. Set **Workflow receives current** to **files or folders** in **Finder**.

    ![Workflow settings](../Images/Automator2.png)

3. Optional: next to **Image**, select **Choose…** and double-click Visual Studio Code to use its icon for the Quick Action.

4. Search for `open` in the list of actions on the left and add **Open Finder Items** to the workflow (double-click or drag it).

5. In the **Open Finder Items** action set **Open with** to **Other…** and select Visual Studio Code.

    ![Open Finder Items action](../Images/Automator3.png)

6. Press `Cmd+S` and save it as `Open in VSCode`.

Right-click a file or folder in Finder and select **Quick Actions > Open in VSCode**:

![Quick Action in the context menu](../Images/Automator4.png)

If the item is missing, enable it in **Quick Actions > Customize…**. To delete it, remove the workflow from `~/Library/Services`.

More about VS Code: see [Visual Studio Code](../Tools/VSCode.md).
