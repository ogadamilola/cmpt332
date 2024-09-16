/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <list.h>

void testListFunctions() {
    LIST *list;
    int result;
    void *item;
    LIST *list2;
    int dummyItem = 42;

    /* Test ListCreate */
    printf("Testing ListCreate:\n");
    list = ListCreate();
    if (list != NULL) {
        printf("List created successfully!\n");
    } else {
        printf("List creation failed!\n");
    }

    /* Test ListCount */
    printf("\nTesting ListCount:\n");
    result = ListCount(list);
    printf("List count: %d\n", result);

    /* Test ListAdd */
    printf("\nTesting ListAdd:\n");
    result = ListAdd(list, &dummyItem);
    printf("ListAdd returned: %d\n", result);

    /* Test ListFirst */
    printf("\nTesting ListFirst:\n");
    item = ListFirst(list);
    printf("ListFirst returned: %p\n", item);

    /* Test ListLast */
    printf("\nTesting ListLast:\n");
    item = ListLast(list);
    printf("ListLast returned: %p\n", item);

    /* Test ListNext */
    printf("\nTesting ListNext:\n");
    item = ListNext(list);
    printf("ListNext returned: %p\n", item);

    /* Test ListPrev */
    printf("\nTesting ListPrev:\n");
    item = ListPrev(list);
    printf("ListPrev returned: %p\n", item);

    /* Test ListCurr */
    printf("\nTesting ListCurr:\n");
    item = ListCurr(list);
    printf("ListCurr returned: %p\n", item);

    /* Test ListRemove */
    printf("\nTesting ListRemove:\n");
    item = ListRemove(list);
    printf("ListRemove returned: %p\n", item);

    /* Test ListConcat */
    printf("\nTesting ListConcat:\n");
    list2 = ListCreate();
    ListConcat(list, list2);
    printf("ListConcat completed.\n");

    /* Test ListFree */
    printf("\nTesting ListFree:\n");
    ListFree(list, NULL);
    printf("ListFree completed.\n");

    /* Test ListTrim */
    printf("\nTesting ListTrim:\n");
    item = ListTrim(list);
    printf("ListTrim returned: %p\n", item);

    /* Test ListSearch */
    printf("\nTesting ListSearch:\n");
    item = ListSearch(list, NULL, NULL);
    printf("ListSearch returned: %p\n", item);
}

int main() {
    printf("Starting list function tests...\n");
    testListFunctions();
    printf("Finished list function tests.\n");
    return 0;
}

