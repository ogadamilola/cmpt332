/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <list.h>


void *ListRemove(LIST* list) {
    if (list == NULL) {
        printf("Error: \"ListRemove\", null list acquired.\n");
        return NULL;
    }

	if (list->current == NULL) {
		printf("Error: \"ListRemove\", no current item to remove.\n");
		return NULL;
	}

	void* itemToReturn = list->current->item;

	NODE* nodeToRemove = list->current;

	if (nodeToRemove->prev != NULL) {
		nodeToRemove->prev->next = nodeToRemove->next;
	} else {
		list->head = nodeToRemove->next;
	}

	if (nodeToRemove->next != NULL) {
		nodeToRemove->next->prev = nodeToRemove->prev;
	} else {
		list->tail = nodeToRemove->prev;
	}

	list->current = nodeToRemove->next;

    list->count--;

    printf("Got to procedure \"ListRemove\".\n");
	return itemToReturn;
}


void ListFree(LIST* list,void(*itemFree) (void*itemFree)){
	if (list == NULL){
	    printf("Error in procedure \"ListFree\", null list acquired. \n" ); 
	}
	
	if (itemFree == NULL){
	    printf("Error in procedure \"ListFree\", null item acquired. \n" ); 
	}

	NODE* current = list->head;
	NODE* nextNode;

	while (current != NULL) {
		nextNode = current->next;
		(*itemFree)(current->item);
		current = nextNode;
	}

	list->head = NULL;
	list->tail = NULL;
	list->count = 0;

	free(list);

	printf("Got to procedure \"ListFree\".\n");
}

void *ListTrim(LIST* list) {
    if (list == NULL) {
        printf("Error: \"ListTrim\", null list acquired.\n");
        return NULL;
    }

	if (list->count == 0) {
		printf("Error: \"ListTrim\", the list is empty.\n");
		return NULL;
	}

	void* itemToReturn = list->tail->item;

	NODE* nodeToRemove = list->tail;

	if (list->count == 1) {
		list->head = NULL;
		list->tail = NULL;
		list->current = NULL;  // No current item
	} else {
		list->tail = nodeToRemove->prev;
		list->tail->next = NULL;
		list->current = list->tail;
	}

	list->count--;

    printf("Got to procedure \"ListTrim\".\n");
    return itemToReturn;
}



