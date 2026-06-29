#include <iostream>
#include <string>
using namespace std;

// --------------- ARRAY LIST ---------------
template <class T>
class ArrayList {
private:
    T data[100];
    int size;

public:
    ArrayList() { 
        size = 0; 
    }
    void add(T value) {
        if (size < 100) {
            data[size++] = value;
        }
    }
    int getSize() { 
        return size;
    }
    T get(int i) {
        return data[i];
    }
};

// --------------- STACK (used for Undo)---------------
class Stack {
private:
    int data[100];
    int top;

public:
    Stack() {
        top = -1;
    }

    void push(int value) {
        if (top < 99) {
            data[++top] = value;
        }
    }

    int pop() {
        if (top >= 0) {
            return data[top--];
        }
        return -1;
    }
    bool empty() { 
        return top == -1;
    }
};

// ---------------- PRIORITY QUEUE ----------------
class Queue {
private:
    string data[100];
    string vehname[100];   
    int type[100];
    int entry[100];
    int front;
    int rear;

public:
    Queue() {
        front = -1;
        rear = -1;
    }

    void enqueue(string value, string name, int t, int e = 0) {
        if (rear < 99) {
            if (front == -1) {
                front = 0;
            }
            rear++;
            data[rear] = value;
            vehname[rear] = name;  
            type[rear] = t;
            entry[rear] = e;
        }
    }
    int getBestIndex() {
        int best = front;

        for (int i = front; i <= rear; i++) {
            if (type[i] < type[best]) {
                best = i;
            }
        }
        return best;
    }

    string getData(int i) { 
        return data[i]; 
    }
    string getName(int i) { 
        return vehname[i]; 
    }   
    int getType(int i) { 
        return type[i];
    }
    int getEntry(int i) { 
        return entry[i];
    }

    void removeAt(int index) {
        for (int i = index; i < rear; i++) {
            data[i] = data[i + 1];
            vehname[i] = vehname[i + 1];
            type[i] = type[i + 1];
            entry[i] = entry[i + 1];
        }
        rear--;
        if (rear < front) {
            front = -1;
            rear = -1;
        }
    }
    bool empty() {
        return (front == -1 || front > rear);
    }
};

// ---------------- VEHICLE NODE ---------------
class VehicleNode {
public:
    string vehicleNumber;
    string vehicleName;
    int vehicleType;
    int slotNumber;
    int entryTime;
    int exitTime;
    int fare;
    bool active;

    VehicleNode* next;

    VehicleNode(string number, string name, int type, int slot, int time) {
        vehicleNumber = number;
        vehicleName = name;
        vehicleType = type;
        slotNumber = slot;
        entryTime = time;
        exitTime = -1;
        fare = 0;
        active = true;
        next = NULL;
    }
};

// --------------- BST --------------
class TreeNode {
public:
    string vehicleNumber;
    TreeNode* left;
    TreeNode* right;

    TreeNode(string v) {
        vehicleNumber = v;
        left = NULL;
        right = NULL;
    }
};

class BST {
public:
    TreeNode* root;

    BST() { 
        root = NULL;
    }

    TreeNode* insert(TreeNode* node, string value) {
        if (node == NULL) {
            return new TreeNode(value);
        }
        if (value < node->vehicleNumber) {
            node->left = insert(node->left, value);
        }
        else {
            node->right = insert(node->right, value);
        }
        return node;
    }

    void inorder(TreeNode* node) {
        if (node == NULL) {
            return;
        }
        inorder(node->left);
        cout << node->vehicleNumber << " ";
        inorder(node->right);
    }
};

// ----------------- PARKING SYSTEM -----------------
class ParkingSystem {
private:
    int* slots;
    int totalSlots;
    Stack undoStack;
    Queue waitingQueue;
    ArrayList<string> vehicleRecord;
    BST tree;
    VehicleNode* head;

public:
    ParkingSystem(int n) {
        totalSlots = n;
        slots = new int[n];

        for (int i = 0; i < n; i++) {
            slots[i] = 0;
        }
        head = NULL;
    }

    int findFreeSlot() {
        for (int i = 0; i < totalSlots; i++) {
            if (slots[i] == 0) {
                return i;
            }
        }
            return -1;
        
    }

    void addVehicle(string number, string name, int type, int slot, int time) {
        VehicleNode* newNode = new VehicleNode(number, name, type, slot, time);
        newNode->next = head;
        head = newNode;
    }

    // ---------------PARK --------------
    void parkVehicle(string number, string name, int type, int entryTime) {

        int slot = findFreeSlot();

        if (slot == -1) {
            cout << "Parking Full! " << number << " added to Waiting Queue." << endl;
            waitingQueue.enqueue(number, name, type, entryTime);
            return;
        }

        slots[slot] = 1;

        addVehicle(number, name, type, slot, entryTime);

        undoStack.push(slot);

        tree.root = tree.insert(tree.root, number);

        vehicleRecord.add(number);

        cout << "Vehicle " << number << " parked at Slot " << slot << endl;
    }

    // --------------- EXIT ----------------
    void exitVehicle(string number) {
        VehicleNode* temp = head;

        while (temp != NULL) {
            if (temp->vehicleNumber == number && temp->active) {

                int exitTime;
                cout << "Enter Exit Time: ";
                cin >> exitTime;

                if (exitTime < temp->entryTime) {
                    cout << "Invalid Time. " << endl;
                    return;
                }

                temp->exitTime = exitTime;
                temp->fare = (exitTime - temp->entryTime) * 10;
                temp->active = false;

                slots[temp->slotNumber] = 0;
                cout << endl;
                cout << "EXIT SUCCESS" << endl;
                cout << "Vehicle: " << number << endl;
                cout << "Slot Freed: " << temp->slotNumber << endl;
                cout << "Fare: Rs " << temp->fare << endl;

                return;
            }
            temp = temp->next;
        }

        cout << "Vehicle not found or already exited" << endl;
    }

    // -------------------- PRIORITY ASSIGN -----------------
    void assignFromQueue() {

        if (!waitingQueue.empty()) {

            int idx = waitingQueue.getBestIndex();

            string num = waitingQueue.getData(idx);
            string name = waitingQueue.getName(idx);   
            int type = waitingQueue.getType(idx);
            int entry = waitingQueue.getEntry(idx);

            waitingQueue.removeAt(idx);

            int slot = findFreeSlot();

            if (slot != -1) {
                slots[slot] = 1;

                addVehicle(num, name, type, slot, entry); 

                undoStack.push(slot);         
                tree.root = tree.insert(tree.root, num);
                vehicleRecord.add(num);

                cout << "PRIORITY Vehicle " << num << " (" << name
                    << ") assigned Slot " << slot << endl;
            }
        }
    }

    // ----------------- UNDO LAST PARK ------------------
    void undoLastPark() {

        if (undoStack.empty() || head == NULL) {
            cout << "Nothing to undo." << endl;
            return;
        }
        int slot = undoStack.pop();
        VehicleNode* toRemove = head;   

        if (!toRemove->active || toRemove->slotNumber != slot) {
            cout << "Cannot undo : state changed since last park. " << endl;
            return;
        }

        slots[slot] = 0;
        head = head->next;

        cout << "Removed vehicle " << toRemove->vehicleNumber
            << " (Slot " << slot << " freed)" << endl;

        delete toRemove;
        assignFromQueue();
    }

    // ------------------ REPORT ---------------------
    void generateReport() {

        cout << "\n--------- PARKING REPORT ---------" << endl;

        cout << "\n--- Currently Parked ---" << endl;
        VehicleNode* temp = head;
        bool anyActive = false;

        while (temp != NULL) {
            if (temp->active) {
                anyActive = true;
                cout << "Vehicle: " << temp->vehicleNumber
                    << " | Name: " << temp->vehicleName
                    << " | Slot: " << temp->slotNumber
                    << " | Entry: " << temp->entryTime << endl;
            }
            temp = temp->next;
        }
        if (!anyActive) {
            cout << "None " << endl;
        }
        cout << endl;
        cout << "--- Exit History --- " << endl;
        temp = head;
        bool anyExited = false;

        while (temp != NULL) {
            if (!temp->active) {
                anyExited = true;
                cout << "Vehicle: " << temp->vehicleNumber
                    << " | Name: " << temp->vehicleName
                    << " | Entry: " << temp->entryTime
                    << " | Exit: " << temp->exitTime
                    << " | Fare: Rs " << temp->fare << endl;
            }
            temp = temp->next;
        }
        if (!anyExited) {
            cout << "None " << endl;
        }
    }

    // --------------- SHOW SLOTS ----------------
    void displaySlots() {
        cout << "\nParking Status: " << endl;

        for (int i = 0; i < totalSlots; i++) {
            cout << "Slot " << i << " -> ";

            if (slots[i] == 1) {
                cout << "Occupied" << endl;
            }
            else {
                cout << "Free" << endl;
            }
        }
    }

    // ---------------- SHOW BST -----------------
    void showSortedVehicles() {
        cout << "\nAll Vehicle Numbers (sorted - BST inorder): ";
        tree.inorder(tree.root);
        cout << endl;
    }
};

// --------------- MAIN ----------------
int main() 
{
    int n;
    cout << "Enter total parking slots: ";
    cin >> n;

    ParkingSystem ps(n);   
    int choice;

    while (true) {

        cout << "\n--------MENU --------\n";
        cout << "1. Park Vehicle" << endl;
        cout << "2. Exit Vehicle" << endl;
        cout << "3. Show Slots" << endl;
        cout << "4. Undo Last Park" << endl;
        cout << "5. Generate Report" << endl;
        cout << "6. Show Sorted Vehicle Record (BST)" << endl;
        cout << "7. Exit Program" << endl;
        cout << "Enter choice: ";
        cin >> choice;

        if (choice == 1) {

            string num;
            string name;
            int type;
            int time;

            cout << "Enter Vehicle Number: ";
            cin >> num;

            cout << "Enter Name: ";
            cin >> name;

            cout << "Enter Type (1=Emergency,2=Regular,3=Normal): ";
            cin >> type;

            cout << "Enter Entry Time: ";
            cin >> time;

            ps.parkVehicle(num, name, type, time);
        }

        else if (choice == 2) {
            string num;
            cout << "Enter Vehicle Number: ";
            cin >> num;

            ps.exitVehicle(num);
            ps.assignFromQueue();
        }

        else if (choice == 3) {
            ps.displaySlots();
        }
        else if (choice == 4) {
            ps.undoLastPark();
        }
        else if (choice == 5) {
            ps.generateReport();
        }
        else if (choice == 6) {
            ps.showSortedVehicles();
        }
        else if (choice == 7) {
            cout << "Exiting program." << endl;
            break;
        }
        else {
            cout << "Invalid choice, try again." << endl;
        }
    }
    return 0;
}