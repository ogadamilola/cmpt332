/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <list.h>

void printInt(void* item) {
    printf("%d ", *(int*)item);
}

int compareInt(void* item1, void* item2) {
    return (*(int*)item1 == *(int*)item2) ? 1 : 0;
}

void testListFunctions() {
    LIST *list;
    LIST *list2;
    LIST *singleItemList;
    LIST *emptyList;
    int result;
    void *item;
    int numbers[] = {10, 20, 30, 40, 50};
    int searchValue = 30;
    int i;
    int newItem = 25;
    int appendItem = 60;
    int prependItem = 5;
    int numbers2[] = {70, 80, 90};
    int singleItem = 100;

    /* Test ListCreate */
    printf("Testing ListCreate:\n");
    list = ListCreate();
    if (list != NULL) {
        printf("List created successfully.\n");
    } else {
        printf("List creation failed.\n");
        return;
    }

    /* Test ListCount on empty list */
    printf("\nTesting ListCount on empty list:\n");
    result = ListCount(list);
    printf("List count: %d (Expected: 0)\n", result);

    /* Test ListAdd */
    printf("\nTesting ListAdd:\n");
    for (i = 0; i < 5; i++) {
        result = ListAdd(list, &numbers[i]);
        printf("Added %d to the list, result: %d\n", numbers[i], result);
    }

    /* Test ListCount after adding items */
    result = ListCount(list);
    printf("List count after adding items: %d (Expected: 5)\n", result);

    /* Test ListFirst */
    printf("\nTesting ListFirst:\n");
    item = ListFirst(list);
    if (item) {
        printf("First item: %d\n", *(int*)item);
    } else {
        printf("List is empty, no first item.\n");
    }

    /* Test ListLast */
    printf("\nTesting ListLast:\n");
    item = ListLast(list);
    if (item) {
        printf("Last item: %d\n", *(int*)item);
    } else {
        printf("List is empty, no last item.\n");
    }

    /* Test ListNext */
    printf("\nTesting ListNext:\n");
    ListFirst(list);
    item = ListNext(list);
    if (item) {
        printf("Next item: %d\n", *(int*)item);
    } else {
        printf("No next item available.\n");
    }

    /* Test ListPrev */
    printf("\nTesting ListPrev:\n");
    item = ListPrev(list);
    if (item) {
        printf("Previous item: %d\n", *(int*)item);
    } else {
        printf("No previous item available.\n");
    }

    /* Test ListCurr */
    printf("\nTesting ListCurr:\n");
    item = ListCurr(list);
    if (item) {
        printf("Current item: %d\n", *(int*)item);
    } else {
        printf("No current item available.\n");
    }

    /* Test ListSearch */
    printf("\nTesting ListSearch for value %d:\n", searchValue);
    item = ListSearch(list, compareInt, &searchValue);
    if (item != NULL) {
        printf("Found item: %d\n", *(int*)item);
    } else {
        printf("Item %d not found.\n", searchValue);
    }

    /* Test ListRemove */
    printf("\nTesting ListRemove:\n");
    item = ListRemove(list);
    if (item != NULL) {
        printf("Removed item: %d\n", *(int*)item);
    } else {
        printf("Remove failed.\n");
    }
    printf("List count after remove: %d (Expected: 4)\n", ListCount(list));

    /* Test ListInsert */
    printf("\nTesting ListInsert:\n");
    result = ListInsert(list, &newItem);
    printf("Inserted %d into the list, result: %d\n", newItem, result);

    /* Test ListAppend */
    printf("\nTesting ListAppend:\n");
    result = ListAppend(list, &appendItem);
    printf("Appended %d to the list, result: %d\n", appendItem, result);

    /* Test ListPrepend */
    printf("\nTesting ListPrepend:\n");
    result = ListPrepend(list, &prependItem);
    printf("Prepended %d to the list, result: %d\n", prependItem, result);

    /* Print the list */
    printf("\nCurrent list contents: ");
    ListFirst(list);
    do {
        printInt(ListCurr(list));
    } while (ListNext(list) != NULL);
    printf("\n");

    /* Test ListTrim */
    printf("\nTesting ListTrim:\n");
    item = ListTrim(list);
    if (item != NULL) {
        printf("Trimmed item: %d\n", *(int*)item);
    } else {
        printf("Trim failed.\n");
    }

    /* Test ListConcat */
    printf("\nTesting ListConcat:\n");
    list2 = ListCreate();
    for (i = 0; i < 3; i++) {
        ListAdd(list2, &numbers2[i]);
    }
    ListConcat(list, list2);
    printf("Concatenated list. New count: %d\n", ListCount(list));

    /* Print the final list */
    printf("\nFinal list contents: ");
    ListFirst(list);
    do {
        printInt(ListCurr(list));
    } while (ListNext(list) != NULL);
    printf("\n");

    /* Edge Case 1: Remove from a single-item list */
    printf("\nTesting remove on a single-item list:\n");
    singleItemList = ListCreate();
    ListAdd(singleItemList, &singleItem);
    item = ListRemove(singleItemList);
    if (item != NULL) {
        printf("Removed item: %d\n", *(int*)item);
    }
    printf("List count after single remove: %d (Expected: 0)\n", ListCount(singleItemList));
    ListFree(singleItemList, NULL);

    /* Edge Case 2: Inserting into an empty list */
    printf("\nTesting insertion into an empty list:\n");
    emptyList = ListCreate();
    result = ListInsert(emptyList, &newItem);
    printf("Inserted %d into the empty list, result: %d\n", newItem, result);
    ListFree(emptyList, NULL);

    /* Edge Case 3: Prepend to empty list */
    printf("\nTesting prepend to an empty list:\n");
    emptyList = ListCreate();
    result = ListPrepend(emptyList, &prependItem);
    printf("Prepended %d to the empty list, result: %d\n", prependItem, result);
    ListFree(emptyList, NULL);

    /* Edge Case 4: Append to empty list */
    printf("\nTesting append to an empty list:\n");
    emptyList = ListCreate();
    result = ListAppend(emptyList, &appendItem);
    printf("Appended %d to the empty list, result: %d\n", appendItem, result);
    ListFree(emptyList, NULL);

    /* Test ListFree */
    printf("\nTesting ListFree:\n");
    ListFree(list, NULL);
    printf("List freed successfully.\n");

    /* Test operations on freed list */
    printf("\nTesting operations on freed list:\n");
    result = ListCount(list);
    printf("Count on freed list: %d (Expected: 0)\n", result);
    item = ListFirst(list);
    printf("First item on freed list: %p\n", item);
}

int main() {
    printf("Starting list function tests...\n");
    testListFunctions();
    printf("Finished list function tests.\n");
    return 0;
}