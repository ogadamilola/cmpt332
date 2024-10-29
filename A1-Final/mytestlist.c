/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <list.h>
#include <string.h>


/* Helper function to compare ints */
int compareInt(void* item1, void* item2) {
    return (*(int*)item1 == *(int*)item2) ? 1 : 0;
}

/* Helper function to compare strings */
int compareString(void* item1, void* item2) {
    return (strcmp((char*)item1, (char*)item2) == 0) ? 1 : 0;
}

typedef void (*PrintFunc)(void*);

/* Helper function to print integers */
void printInt(void* item) {
    printf("%d ", *(int*)item);
}

/* Helper function to print strings */
void printString(void* item) {
    printf("\"%s\" ", (const char*)item);
}

/* Function to print the current state of the list */
void printListState(LIST *list, PrintFunc printFunc) {
    void *item;
    printf("Current list contents: ");
    ListFirst(list);
    do {
        item = ListCurr(list);
        if (item != NULL) {
            printFunc(item);
        }
    } while (ListNext(list) != NULL);
    printf("\n");
}

/***** Test Case 1: Basic List Creation and Addition *****/
void testBasicListCreationAndAddition() {
    LIST *list = ListCreate();
    int items[3];
    int i;
    int prependItem = 5;
    int appendItem = 40;
    int insertItem = 25;

    if (list != NULL) {
        printf("Test Case 1: List created successfully.\n");
        items[0] = 10; items[1] = 20; items[2] = 30;

        /* Tests ListAdd by adding elements */

        for (i = 0; i < 3; i++) {
            ListAdd(list, &items[i]);
            printf("Added %d to the list.\n", items[i]);
        }

        /* Tests for prepend, append and insert */

        ListPrepend(list, &prependItem);
        printf("Prepended %d to the list.\n", prependItem);

        ListAppend(list, &appendItem);
        printf("Appended %d to the list.\n", appendItem);

        ListInsert(list, &insertItem);
        printf("Inserted %d to the list before the current item.\n",\
        insertItem);

        printf("List count after additions: %d (Expected: 6)\n",\
        ListCount(list));
        printListState(list, printInt);
        printf("(Expected: 5 10 20 30 25 40)\n");
    } else {
        printf("Test Case 1: List creation failed.\n");
    }
    ListFree(list, NULL);
    printf("\n");
}


/***** Test Case 2: Maximum Node Limit *****/
void testMaximumNodeLimit() {
    LIST *list = ListCreate();
    int i;
    int overflowItem = 100;
    int result;

    /* Fills up list then tries to add one extra node */

    if (list != NULL) {
        for (i = 0; i < MAX_NODE; i++) {
            int itemValue = i;
            ListAdd(list, &itemValue);
        }
        printf("Test Case 2: List count after reaching MAX_NODE:"\
        "%d (Expected: %d)\n", ListCount(list), MAX_NODE);

        result = ListAdd(list, &overflowItem);
        if (result != 0) {
            printf("Adding item beyond MAX_NODE failed as expected.\n");
        }
    }
    ListFree(list, NULL);
    printf("\n");
}

/***** Test Case 3: List Traversal *****/
void testListTraversal() {
    LIST *list = ListCreate();
    int items[5];
    int i;
    void *firstItem;
    void *lastItem;
    void *nextItem;
    void *prevItem;

    items[0] = 10; items[1] = 20; items[2] = 30; items[3] = 40; items[4] = 50;

    for (i = 0; i < 5; i++) {
        ListAdd(list, &items[i]);
    }

    /* Various traversals to test item and NULL returns*/

    printf("Test Case 3: Traversal tests\n");

    firstItem = ListFirst(list);
    printf("First item: %d (Expected: 10)\n", *(int *)firstItem);

    prevItem = ListPrev(list);
    if (prevItem != NULL) {
        printf("Previous item: %d (Expected: NULL)\n", *(int *)prevItem);
    } else {
        printf("Previous item: NULL (Expected: NULL)\n");
    }

    nextItem = ListNext(list);
    if (nextItem != NULL) {
        printf("Next item: %d (Expected: 20)\n", *(int *)nextItem);
    } else {
        printf("Next item: NULL (Expected: 20)\n");
    }

    lastItem = ListLast(list);
    printf("Last item: %d (Expected: 50)\n", *(int *)lastItem);

    nextItem = ListNext(list);
    if (nextItem != NULL) {
        printf("Next item: %d (Expected: NULL)\n", *(int *)nextItem);
    } else {
        printf("Next item: NULL (Expected: NULL)\n");
    }

    prevItem = ListPrev(list);
    if (prevItem != NULL) {
        printf("Previous item: %d (Expected: 40)\n", *(int *)prevItem);
    } else {
        printf("Previous item: NULL (Expected: 40)\n");
    }

    ListFree(list, NULL);
    printf("\n");
}

/***** Test Case 4: List Deletion *****/
void testListDeletion() {
    LIST *list = ListCreate();
    int items[5];
    int i;
    void *trimmedItem = NULL;
    int currentCount = 0;
    void *removedItem = NULL;

    items[0] = 10; items[1] = 20; items[2] = 30; items[3] = 40; items[4] = 50;

    for (i = 0; i < 5; i++) {
        ListAdd(list, &items[i]);
    }
    printf("Test Case 4: Deletion and Trim tests\n");

    /* Tests trimming of list */

    trimmedItem = ListTrim(list);
    if (trimmedItem != NULL) {
        printf("Trimmed item: %d (Expected: 50)\n", *(int *)trimmedItem);
    } else {
        printf("Error: No item was trimmed.\n");
    }

    /* Tests removal of items in list */

    ListFirst(list);
    while (ListCount(list) > 0) {
        currentCount = ListCount(list);
        removedItem = ListRemove(list);
        if (removedItem != NULL) {
            printf("Removed item: %d\n", *(int *)removedItem);
        } else {
            printf("Error: No item was removed.\n");
        }

        printf("List count after removal: %d (Expected: %d)\n",\
        ListCount(list), currentCount - 1);

        if (ListCount(list) > 0) {
            ListFirst(list);
        }
    }

    ListFree(list, NULL);
    printf("\n");
}


/***** Test Case 5: List Concatenation *****/
void testListConcatenation() {
    LIST *list1 = ListCreate();
    LIST *list2 = ListCreate();
    int items1[3];
    int items2[2];
    int i;

    items1[0] = 10; items1[1] = 20; items1[2] = 30;
    items2[0] = 40; items2[1] = 50;

    /* Loads vars into lists */
    for (i = 0; i < 3; i++) {
        ListAdd(list1, &items1[i]);
    }
    for (i = 0; i < 2; i++) {
        ListAdd(list2, &items2[i]);
    }

    /* Tests concatenation of lists */
    printf("Test Case 5: Concatenation tests\n");
    ListConcat(list1, list2);
    printf("List count after concatenation: %d\n", ListCount(list1));
    printf("List count of second list (should be 0): %d\n", ListCount(list2));

    printListState(list1, printInt);
    printf("(Expected: 10 20 30 40 50)\n");

    ListFree(list1, NULL);
    ListFree(list2, NULL);
    printf("\n");
}

/***** Test Case 6: List Search *****/
void testListSearch() {
    LIST *list = ListCreate();
    int items[5];
    int i;
    int searchValue = 20;
    void *foundItem;
    items[0] = 10; items[1] = 20; items[2] = 30; items[3] = 40; items[4] = 50;

    for (i = 0; i < 5; i++) {
        ListAdd(list, &items[i]);
    }
    printf("Test Case 6: Search tests\n");

    list->current = list->head;

    /* Tests search when item will be found */

    foundItem = ListSearch(list, compareInt, &searchValue);
    if (foundItem) {
        printf("Found item: %d (Expected: %d)\n",\
        *(int *)foundItem, searchValue);
    } else {
        printf("Item %d not found. (Expected: %d)\n",\
        searchValue, searchValue);
    }

    list->current = list->current->next;

    /* Tests search when item will not be found */

    foundItem = ListSearch(list, compareInt, &searchValue);
    if (foundItem) {
        printf("Found item: %d (Expected: %d)\n",\
        *(int *)foundItem, searchValue);
    } else {
        printf("Item %d not found. (Expected: Not found)\n", searchValue);
    }

    ListFree(list, NULL);
    printf("\n");
}

/***** Test Case 7: Error Handling *****/
/* Tests functions with empty and null lists */
void testErrorHandling() {
    LIST *nullList = NULL;
    LIST *emptyList = ListCreate();
    LIST *singleItemList = ListCreate();
    int singleItem = 10;

    ListAppend(singleItemList, &singleItem);

    printf("Test Case 7: Error handling tests\n");

    printf("Testing ListCount on NULL list: ");
    printf("%s (Expected: Error)\n", ListCount(nullList) == -1 ?\
    "Error" : "No Error");

    printf("Testing ListAdd on NULL list: ");
    printf("%d (Expected: -1)\n", ListAdd(nullList, NULL));

    printf("Testing ListRemove on NULL list: ");
    printf("%s (Expected: NULL)\n", ListRemove(nullList) == NULL ?\
    "NULL returned" : "Item removed");

    printf("Testing ListFirst on NULL list: ");
    printf("%s (Expected: NULL)\n", ListFirst(nullList) == NULL ?\
    "NULL returned" : "Item found");

    printf("Testing ListCount on empty list: ");
    printf("%d (Expected: 0)\n", ListCount(emptyList));

    printf("Testing ListFirst on empty list: ");
    printf("%s (Expected: NULL)\n", ListFirst(emptyList) == NULL ?\
    "NULL returned" : "Item found");

    printf("Testing ListLast on empty list: ");
    printf("%s (Expected: NULL)\n", ListLast(emptyList) == NULL ?\
    "NULL returned" : "Item found");

    printf("Testing ListRemove on empty list: ");
    printf("%s (Expected: NULL)\n", ListRemove(emptyList) == NULL ?\
    "NULL returned" : "Item removed");

    printf("Testing ListNext on empty list: ");
    printf("%s (Expected: NULL)\n", ListNext(emptyList) == NULL ?\
    "NULL returned" : "Item found");

    printf("Testing ListPrev on empty list: ");
    printf("%s (Expected: NULL)\n", ListPrev(emptyList) == NULL ?\
    "NULL returned" : "Item found");

    printf("Testing ListNext on single item list: ");
    printf("%s (Expected: NULL)\n", ListNext(singleItemList) == NULL ?\
    "NULL returned" : "Item found");

    printf("Testing ListPrev on single item list: ");
    printf("%s (Expected: NULL)\n", ListPrev(singleItemList) == NULL ?\
    "NULL returned" : "Item found");

    printf("Testing ListRemove on single item list: ");
    printf("%d (Expected: 10)\n", *(int *)ListRemove(singleItemList));

    printf("Testing ListCount after removal on single item list: ");
    printf("%d (Expected: 0)\n", ListCount(singleItemList));

    ListFree(emptyList, NULL);
    ListFree(singleItemList, NULL);
    printf("\n");
}

/***** Test Case 8: String Handling *****/
void testStringHandling() {
    LIST *list = ListCreate();
    const char* items[3] = {"laptop", "keys", "chips"};
    const char* prependItem = "hello";
    const char* appendItem = "cat";
    const char* insertItem = "bowl";
    void *foundItem;
    const char* searchValue = "laptop";
    int i = 0;
    int currentCount = 0;
    void *removedItem = NULL;

    if (list != NULL) {
        printf("Test Case 7: List created successfully.\n");

        /* Adds initial items to the list */
        for (i = 0; i < 3; i++) {
            ListAdd(list, (void*)items[i]);
            printf("Added \"%s\" to the list.\n", items[i]);
        }

        /* Prepend, append, and insert operations */
        ListPrepend(list, (void*)prependItem);
        printf("Prepended \"%s\" to the list.\n", prependItem);

        ListAppend(list, (void*)appendItem);
        printf("Appended \"%s\" to the list.\n", appendItem);

        ListInsert(list, (void*)insertItem);
        printf("Inserted \"%s\" to the list before the current item.\n",\
               insertItem);

        /* List count and contents */
        printf("List count after additions: %d (Expected: 6)\n",\
               ListCount(list));
        printListState(list, printString);
        printf("(Expected contents: \"%s\", \"%s\", \"%s\", \"%s\", "\
               "\"%s\", \"%s\")\n",
               prependItem, items[0], items[1], insertItem, items[2],\
               appendItem);

        /* Search Tests */
        printf("Test Case 7: Search tests\n");

        foundItem = ListSearch(list, compareString, (void*)searchValue);
        if (foundItem) {
            printf("Found item: \"%s\" (Expected: \"%s\")\n", (const char *)\
            foundItem, searchValue);
        } else {
            printf("Item \"%s\" not found. (Expected: \"%s\")\n",\
                 searchValue, searchValue);
        }

        searchValue = "notfound";
        foundItem = ListSearch(list, compareString, (void*)searchValue);
        if (foundItem) {
            printf("Found item: \"%s\" (Expected: Not found)\n",\
            (const char *)foundItem);
        } else {
            printf("Item \"%s\" not found. (Expected: Not found)\n",\
            searchValue);
        }

        /* Removal Tests */
        ListFirst(list);
        while (ListCount(list) > 0) {
            currentCount = ListCount(list);
            removedItem = ListRemove(list);
            if (removedItem != NULL) {
                printf("Removed item: \"%s\"\n", (const char *)removedItem);
            } else {
                printf("Error: No item was removed.\n");
            }
            printf("List count after removal: %d (Expected: %d)\n",\
            ListCount(list), currentCount - 1);
        }

    } else {
        printf("Test Case 7: List creation failed.\n");
    }

    ListFree(list, NULL);
    printf("\n");
}




int main() {
    /* Function calls for tests */
    printf("Starting test cases...\n");
    testBasicListCreationAndAddition();
    testMaximumNodeLimit();
    testListTraversal();
    testListDeletion();
    testListConcatenation();
    testListSearch();
    testErrorHandling();
    testStringHandling();
    printf("Finished test cases.\n");
    return 0;
}