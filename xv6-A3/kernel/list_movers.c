/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include "list.h"

int ListCount(LIST* list){
    /* Checks if null else returns count */
    if (list == NULL){
        printf("Error in procedure \"ListCount\", null list acquired. \n");
    } else {
        return list->count;
    }
    return 0;
}

void *ListFirst(LIST* list) {
    if (list == NULL) {
        printf("Error: \"ListFirst\", null list acquired.\n");
        return NULL;
    }

    if (list->count == 0){
        printf("Warning: \"ListFirst\", list is empty.\n");
        return NULL;
    }

    /* Sets current to head of list */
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

    /* Sets current to tail of list */
    list->current = list->tail;
    return list->tail->item;
}

void *ListNext(LIST* list) {
    if (list == NULL) {
        printf("Error: \"ListNext\", null list acquired.\n");
        return NULL;
    }

    if (list->current == NULL) {
        /* printf("Warning: \"ListNext\", current node is NULL.\n"); */
        return NULL;
    }

    if (list->count == 0){
        printf("Warning: \"ListNext\", list is empty.\n");
        return NULL;
    }

    if (list->current->next == NULL) {
        return NULL;
    }

    /* Sets current to next element in list */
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

    /* Sets current to previous element in list */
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

    /* Returns current item in list */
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

    /* While not at end of list */
    while (current != NULL) {
        if (comparator(current->item, comparisonArg) == 1) {
            /* Returns searched item if found */
            list->current = current;
            return current->item;
        }
        current = current->next;
    }

    /* Else returns NULL */
    list->current = NULL;

    return NULL;
}
