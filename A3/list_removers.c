/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <list.h>


void *ListRemove(LIST* list) {
	NODE* nodeToRemove = NULL;
	void* itemToReturn = NULL;
    if (list == NULL) {
        printf("Error: \"ListRemove\", null list acquired.\n");
        return NULL;
    }

	if (list->current == NULL) {
		printf("Error: \"ListRemove\", no current item to remove.\n");
		return NULL;
	}

	nodeToRemove = list->current;
	itemToReturn = list->current->item;

	/* Adjusting previous pointer of deleted node */
	if (nodeToRemove->prev != NULL) {
		nodeToRemove->prev->next = nodeToRemove->next;
	} else {
		list->head = nodeToRemove->next;
	}

	/* Adjusting next pointer of deleted node */
	if (nodeToRemove->next != NULL) {
		nodeToRemove->next->prev = nodeToRemove->prev;
	} else {
		list->tail = nodeToRemove->prev;
	}

	/* Setting new current node */
	list->current = nodeToRemove->next;

	/* Decrementing count */
    list->count--;

	return itemToReturn;
}


void ListFree(LIST *list, void (*itemFree)(void *)) {
	NODE *current = NULL;
	NODE *next;
	if (list == NULL) {
		printf("Error: \"ListFree\", null list acquired.\n");
		return;
	}

	current = list->head;

	/* Frees each node */
	while (current != NULL) {
		next = current->next;

		/* Frees the item */
		if (current->item && itemFree) {
			(*itemFree)(current->item);
		}

		current = next;
	}

	/* Reset the list pointers */
	list->head = NULL;
	list->tail = NULL;
	list->current = NULL;
	list->count = 0;

}


void *ListTrim(LIST* list) {
	void* itemToReturn = NULL;
	NODE* nodeToRemove = NULL;
    if (list == NULL) {
        printf("Error: \"ListTrim\", null list acquired.\n");
        return NULL;
    }

	if (list->count == 0) {
		printf("Error: \"ListTrim\", the list is empty.\n");
		return NULL;
	}

	list->current = list->tail;


	nodeToRemove = list->current;
	itemToReturn = list->current->item;

	/* Adjusting previous pointer of deleted node */
	if (nodeToRemove->prev != NULL) {
		nodeToRemove->prev->next = nodeToRemove->next;
	} else {
		list->head = nodeToRemove->next;
	}

	/* Adjusting next pointer of deleted node */
	if (nodeToRemove->next != NULL) {
		nodeToRemove->next->prev = nodeToRemove->prev;
	} else {
		list->tail = nodeToRemove->prev;
	}

	/* Setting new current node */
	list->current = nodeToRemove->next;

	/* Decrementing count */
	list->count--;

    return itemToReturn;
}



