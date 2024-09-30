/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <list.h>

void *ListFirst(LIST* list) {
    if (list == NULL) {
        printf("Error: \"ListFirst\", null list acquired.\n");
        return NULL;
    }

    if (list->count == 0){
        printf("Warning: \"ListFirst\", list is empty.\n");
        return NULL;
    }

    list->current = list->head;
    return list->current->item;
}

void *ListLast(LIST* list) {
    if (list == NULL) {
        printf("Error: \"ListLast\", null list acquired.\n");
        return NULL;
    }

    if (list->count == 0){
        printf("Warning: \"ListLast\", list is empty.\n");
        return NULL;
    }

    list->current = list->tail;
    return list->tail->item;
}

void *ListNext(LIST* list) {
    if (list == NULL) {
        printf("Error: \"ListNext\", null list acquired.\n");
        return NULL;
    }

    if (list->current == NULL) {
        printf("Warning: \"ListNext\", current node is NULL.\n");
        return NULL;
    }

    if (list->count == 0){
        printf("Warning: \"ListNext\", list is empty.\n");
        return NULL;
    }

    if (list->current->next == NULL) {
        return NULL;
    }

    list->current = list->current->next;

    return list->current->item;
}

void *ListPrev(LIST* list) {
    if (list == NULL) {
        printf("Error: \"ListPrev\", null list acquired.\n");
        return NULL;
    }

    if (list->current == NULL) {
        printf("Warning: \"ListPrev\", current node is NULL.\n");
        return NULL;
    }

    if (list->count == 0){
        printf("Warning: \"ListPrev\", list is empty.\n");
        return NULL;
    }

    if (list->current->prev == NULL) {
        return NULL;
    }

    list->current = list->current->prev;

    return list->current->item;
}

void *ListCurr(LIST* list) {
    if (list == NULL) {
        printf("Error: \"ListCurr\", null list acquired.\n");
        return NULL;
    }

    if (list->count == 0){
        printf("Warning: \"ListCurr\", list is empty.\n");
        return NULL;
    }

    return list->current->item;
}

void *ListSearch(LIST* list, int (*comparator) (void* item1, void* item2), 
                 void* comparisonArg) {
    NODE *current = list->current;
    
    if (list == NULL) {
        printf("Error: \"ListSearch\", null list acquired.\n");
        return NULL;
    }

    if (list->count == 0){
        printf("Warning: \"ListSearch\", list is empty.\n");
        return NULL;
    }


    while (current != NULL) {
        if (comparator(current->item, comparisonArg) == 1) {
            list->current = current;
            return current->item;
        }
        current = current->next;
    }

    list->current = NULL;

    return NULL;
}
